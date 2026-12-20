---
type: project
status: evaluating
description: Evaluation of alialjaffer/openziti-operator as a declarative replacement for imperative OpenZiti Kubernetes scripts and analysis of Gateway API compatibility
related_projects:
  - 2027-flux-devsecops-platform
  - declarative-openziti-services
related_areas:
  - infra-orchestration
  - security-identity
---

# Evaluation: `alialjaffer/openziti-operator`

- **Repository**: <https://github.com/alialjaffer/openziti-operator>
- **Evaluated state**: `main` at commit `8958176` (2026-11-12), latest release `v0.4.0` (2026-10-31)
- **Local baseline compared**: `kubernetes/infra-addons/components/openziti/` (`router-enrollment-job.yaml`, `enroll-router.sh`, `ext-jwt-signer-job.yaml`, `configure-ext-jwt.sh`) and `docs/1-projects/dark-k3s-stack.md`

---

## 1. Verdict & Recommendation

**Adopt with guardrails** to replace the imperative Kubernetes Jobs/shell scripts in `kubernetes/infra-addons/components/openziti/` and manage Dark K3s services, routers, and identities declaratively via Flux.

- **Why adopt over the current scripts/Jobs**: The operator eliminates brittle `curl` + `grep` + `awk` shell loops against the `ziti` CLI, handles idempotency, JWT renewal, certificate rotation, status conditions, and unlocks `ZitiApp`, `ZitiIdentity`, `ZitiAccessPolicy`, `ZitiSidecar`, and `cert-manager` (`ZitiCA`) for Phases 2–4 of `dark-k3s-stack`.
- **Do not wait for a native OpenZiti Gateway API operator**: None exists with production maturity, and Gateway API (`HTTPRoute`) does not map 1:1 to OpenZiti's L4 intercept model. If Gateway API routing ergonomics are desired later, pair a standard Gateway API controller (e.g., Envoy Gateway) behind a `ZitiApp`.

---

## 2. Repository & Commit-History Assessment

### Maturity & Activity
- **Project profile**: Created 2026-09-30, Apache-2.0 license, 3 stars, 1 fork, single maintainer (`alialjaffer`).
- **Velocity**: 7 releases (`v0.1.0` on 2026-09-30 through `v0.4.0` on 2026-10-31), 70+ PRs, active commits through 2026-11-12 (`8958176`).

### Engineering Quality (Strong for Its Age)
- **Test coverage**: Unit tests, `envtest` integration tests, `-race` tests, end-to-end tests (`test/e2e/`), and CRD CEL validation tests.
- **Production hardening visible in recent commits**:
  - `ae45833` (2026-11-11): Capped jittered retries, connection pool sizing, and deadlines on outbound Ziti API calls.
  - `cfe5c45` (2026-11-03): Concurrent listing of independent Ziti entities on hot paths.
  - `fd3c4e7` (2026-10-31): Manager `PodDisruptionBudget` alongside e2e and race test coverage.
  - `48d7654` (2026-10-30): Kubernetes `Warning` events recorded on reconcile failures.
  - `ab68f9f` / `e603216` (2026-11-11): Prompt Go (`1.27.4`) and `golang.org/x/net` CVE updates.
  - Built-in Prometheus metrics + Grafana dashboard (`charts/chart/dashboards/ziti-operator.json`), `audit` subcommand, orphan sweeper, `Manage`/`Adopt`/`Observe` management policies, and clear ADRs (`docs/adr/`).
- **Flux-friendly packaging**:
  - OCI Helm chart: `oci://ghcr.io/alialjaffer/charts/ziti-operator`
  - Distroless container image: `ghcr.io/alialjaffer/openziti-operator`

---

## 3. Comparison vs. Current Imperative Jobs & Scripts

| Current Component | Operator Equivalent | Improvement & Migration Notes |
|---|---|---|
| `router-enrollment-job.yaml` + `enroll-router.sh` | `ZitiRouter` | Reconciles the edge router entity, automatically renews expired enrollment JWTs, removes the JWT from the Secret once enrolled, and can optionally manage the router `Deployment`, `PVC`, and `Service` via `spec.deployment`. **Secret key difference**: writes `enrollment.jwt` (plus `docker-compose.yml` and `router.yaml`), whereas the current script writes `enrollmentJwt` for the `ziti-router` Helm chart. Either adjust chart secret key expectations or let `ZitiRouter` (`spec.deployment`) manage the router workload. |
| `ext-jwt-signer-job.yaml` + `configure-ext-jwt.sh` | `ZitiJwtSigner` + `ZitiAuthPolicy` | Declaratively manages Auth0/OIDC external JWT signers and auth policies without waiting loops or `grep`/`awk` ID parsing. Works out of the box for Auth0 (`https://` JWKS). **Kind Keycloak gotcha**: `ZitiJwtSigner` enforces `^https://` on `spec.keys.jwksEndpoint.url` via CRD CEL validation, which rejects the current local `http://keycloak.keycloak.svc.cluster.local/...` endpoint unless local Keycloak serves HTTPS or `spec.keys.certPEM` is used. |
| Future Dark K3s Phases 2–4 (`dark-k3s-stack.md`) | `ZitiApp`, `ZitiIdentity`, `ZitiGroup`, `ZitiAccessPolicy`, `ZitiSidecar`, `ZitiPortForward`, `ZitiCA` | Unlocks declarative service publishing, certificate-based workload identity via `cert-manager`, posture checks, and sidecar injection without writing custom scripts. |

Note: Keep `ziti-controller` itself deployed via the official `openziti` Helm chart (`ziti-controller` `3.1.1`). The operator manages Ziti entities *through* the Edge Management API (`ZitiConnection`), not the controller installation.

---

## 4. Gateway API Compatibility Analysis

- **No native Gateway API support**: `alialjaffer/openziti-operator` does **not** implement Kubernetes Gateway API resources (`Gateway`, `GatewayClass`, `HTTPRoute`, `TCPRoute`, `TLSRoute`). It exposes applications via `ZitiApp` CRDs or `ziti.alialjaffer.com/expose: "true"` annotations on `Service` and `networking.k8s.io/v1` `Ingress`.
- **Why Gateway API is an awkward 1:1 fit for OpenZiti**:
  - OpenZiti intercepts traffic at L4 (service domain/IP + port + TCP/UDP protocol) and does not perform L7 HTTP path/header routing natively.
  - Even for standard `Ingress`, `openziti-operator` rejects multi-backend path rules unless `ziti.alialjaffer.com/via-ingress: "true"` and `ziti.alialjaffer.com/ingress-backend` are set to route through an ingress controller `Service`.
- **Recommended pattern if Gateway API ergonomics are wanted**:
  - Deploy a standard Gateway API controller (e.g., Envoy Gateway) inside the cluster for L7 `HTTPRoute` routing, and expose the Gateway's internal `ClusterIP` `Service` over OpenZiti via a `ZitiApp` (or `Service` annotation).
  - *(Distinct from north-south controller/router ingress)*: Official `openziti/helm-charts` supports Gateway API `TLSRoute` for TLS passthrough *into* `ziti-controller`/`ziti-router`, which solves external edge connectivity rather than internal service exposure.

---

## 5. Risks & Guardrails Before Adopting

1. **Bus factor = 1 & `v1alpha1` breaking changes**:
   - Single maintainer; `docs/adr/0004-backward-compatible-roadmap.md` explicitly documents planned breaking cleanups for a future `v1alpha2` (e.g., `hostedBy` -> `hostingRouters`, `deletionPolicy` default `Delete` -> `Orphan`, removing `ZitiJwtSigner` implicit auth policy creation), with no conversion webhook yet.
   - **Guardrail**: Explicitly set `deletionPolicy: Orphan` on all CRs so Flux pruning or manifest removal cannot delete live Ziti entities; pin both the Helm chart version and container image digest in Flux.
2. **OpenZiti & Kubernetes version gap**:
   - Operator CI tests against Ziti `v2.0.4` (`openziti/ziti-cli:2.0.4`) and Kubernetes `v1.36.2` / `envtest` `1.37.0`, whereas this repo currently uses `ziti-controller` Helm chart `3.1.1` (router image/controller `1.7.2`) and Kind `v1.32.0`.
   - **Guardrail**: Spike and verify all needed CRDs (`ZitiConnection`, `ZitiRouter`, `ZitiJwtSigner`, `ZitiApp`) in the local Kind integration suite (`make test-flux-d2`) against the current controller before deploying to K3s.
3. **Local Kind Keycloak HTTP constraint**:
   - `ZitiJwtSigner` requires `https://` for `jwksEndpoint.url`. Verify whether to add TLS to the local Kind Keycloak deployment or configure `certPEM` in Kind tests.
4. **Upstream `v0.4.0` `connection.managerCreates: true` bug**:
   - `ZitiConnectionReconciler.SetupWithManager` only watches `ZitiConnection` events, so `ensureDefaultConnection` inside `Reconcile()` never triggers on a fresh cluster with zero `ZitiConnection` objects. Declare `ZitiConnection/default` explicitly in the fleet's Layer 2 `infra-config` (`kubernetes/fleet/<cluster>/infra-config/manifests/openziti/connection.yaml`) with `connection.create: false`.
5. **OpenZiti `1.7.x` router bootstrap env requirement**:
   - `openziti/ziti-router:1.7.2` (selected automatically from the controller version) requires `ZITI_CTRL_ADVERTISED_ADDRESS` and `ZITI_CTRL_ADVERTISED_PORT` to bootstrap its config (resolved in OpenZiti `2.0+`). Pass both via `ZitiRouter.spec.deployment.extraEnv`.

---

## 6. Implemented 3-Layer Architecture & Migration Paths

Following `docs/1-projects/dark-k3s-stack/addon-architecture.md`, generic controllers stay strictly in `kubernetes/infra-addons/` (with zero `Kustomization` policy exceptions) while cluster-specific operator CRs live in Layer 2 `kubernetes/fleet/<cluster>/infra-config/`:

- **Layer 1 (`kubernetes/infra-addons/components/`)**:
  - `components/openziti`: Shared base (`namespace.yaml` + `ziti-controller` HelmRelease).
  - `components/openziti-jobs`: Legacy imperative Jobs and `ziti-router` HelmRelease (kept active on `kubernetes/fleet/k3s` until cutover).
  - `components/openziti-operator`: Generic controller install (`ziti-operator` v0.4.0 HelmRelease + `ziti-operator-cred-sync` Job with extracted `scripts/sync-credentials.sh` ConfigMap).
- **Layer 2 (`kubernetes/fleet/kind/infra-config/`)**:
  - `Kustomization/infra-config` (`dependsOn: [infra-addons]`) applies `kind`'s `ZitiConnection/default` and `ZitiRouter/ziti-router` (`deletionPolicy: Orphan`), verified end-to-end by `bin/tests/flux-d2/test.sh`.

Both cutover paths for `k3s` (**Path A: Replace & Re-register** and **Path B: In-place `Adopt`**) and ready-to-use manifests (`adopt-router-patch.yaml`, `auth0-jwt-signer.yaml`) are documented in `kubernetes/infra-addons/components/openziti-operator/migration/README.md`.
