# Kyverno UI on OpenZiti Overlay Network

## Goal
Extend the existing `kubernetes/infra-addons/components/kyverno` Flux D2 component (already wired into `kind` and `k3s` fleets) with Kyverno's official UI (Policy Reporter with UI and Kyverno plugin enabled), and expose the Policy Reporter UI service exclusively on the OpenZiti overlay network at `kyverno.ziti:80`.

## Architecture
- **Existing Kyverno Component (`main`)**: Deploys `kyverno` (`3.9.2`) and `kyverno-policies` into the `kyverno` namespace.
- **Policy Reporter (`3.11.2`)**: Added to `components/kyverno` via Helm chart `policy-reporter` from `https://kyverno.github.io/policy-reporter` (`releaseName: policy-reporter`, `targetNamespace: kyverno`, `dependsOn: kyverno`), with:
  - `ui.enabled: true`
  - `plugin.kyverno.enabled: true`
  - Exposes ClusterIP service `policy-reporter-ui.kyverno.svc.cluster.local:8080`.
- **OpenZiti Service Exposure**:
  - A Flux-managed Kubernetes Job (`ziti-expose-kyverno-ui` in `openziti` namespace, without ArgoCD annotations) runs `scripts/expose-kyverno-ui.sh` with `openziti/ziti-cli:0.34.1` to idempotently configure:
    - `intercept.v1` config `kyverno-ui-intercept`: `kyverno.ziti:80` (TCP)
    - `host.v1` config `kyverno-ui-host`: `policy-reporter-ui.kyverno.svc.cluster.local:8080` (TCP)
    - Service `kyverno-ui` bound to those configs
    - Bind policy `kyverno-ui-bind` allowing `@ziti-router` to host the service
    - Dial policy `kyverno-ui-dial` allowing `#kyverno-ui-clients` to dial the service
    - Service-edge-router policy `kyverno-ui-serp` (`@kyverno-ui` -> `#all`)
    - Edge-router policy `kyverno-ui-erp` (`#kyverno-ui-clients` -> `#all`)

## Design Decisions
1. **Follow `origin/main` Component Conventions**: Values live in `values/default-policy-reporter.values.yaml`, scripts live in `scripts/expose-kyverno-ui.sh`, and `generatorOptions` uses `labels: reconcile.fluxcd.io/watch: Enabled`.
2. **Flux D2 `valuesFrom` Pattern**: Policy Reporter does not set `spec.values`; it layers `default-policy-reporter-values` with optional `${CLUSTER_NAME}-policy-reporter-values`.
3. **Explicit `releaseName`**: `policy-reporter` sets `spec.releaseName: policy-reporter` so the UI Kubernetes Service is predictably named `policy-reporter-ui`.
4. **Flux `postBuild` Escaping**: All shell variables and command substitutions in `scripts/expose-kyverno-ui.sh` are escaped with `$$` (`$$VAR`, `$${VAR}`, `$$(...)`) so Flux `postBuild.substituteFrom` preserves shell semantics.
5. **Async Router Identity Readiness**: `expose-kyverno-ui.sh` waits for both the Ziti controller API and the `ziti-router` identity (created asynchronously by `ziti-router-enroll`) before creating `@ziti-router` policies.

## Verification Checklist
- [x] `kubectl kustomize kubernetes/infra-addons > /dev/null`
- [x] `kubectl kustomize kubernetes/fleet/kind > /dev/null`
- [x] `kubectl kustomize kubernetes/fleet/k3s > /dev/null`
- [x] `bash -n bin/tests/flux-d2/test.sh`
- [ ] `yamllint` pre-commit check passed
- [ ] Live Kind integration test (`./bin/k8s/setup-kind-local-registry.sh && ./bin/tests/flux-d2/test.sh`)

## Usage: Granting Client Access to `http://kyverno.ziti`
Any enrolled OpenZiti client identity with the `#kyverno-ui-clients` role attribute can dial `http://kyverno.ziti` (intercepted on TCP port 80 and forwarded by `ziti-router` to `policy-reporter-ui.kyverno.svc.cluster.local:8080`).

```sh
ziti edge create identity user <client-name> -a kyverno-ui-clients -o <client-name>.jwt
# Or add the attribute to an existing identity:
ziti edge update identity <client-name> -a kyverno-ui-clients
```
