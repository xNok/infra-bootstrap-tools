---
type: resource
description: Flux Operator and Flux D2 OCI GitOps architecture, values layering, AWS-Addon separation of concerns, ResourceSet, and ExternalArtifact patterns.
related_projects:
  - 2027-flux-devsecops-platform
related_areas:
  - infra-orchestration
---

# Flux (Flux Operator & Flux D2 OCI GitOps)

## Overview

In `infra-bootstrap-tools`, **Flux Operator** manages the Flux CD lifecycle using **branchless, Gitless OCI GitOps** (adapted from ControlPlane's Flux D2 reference into a single monorepo). Instead of polling Git branches with fragile directory overlays, the monorepo publishes separate immutable OCI artifacts per concern.

---

## 1. Monorepo D2 Layout & Artifact Separation

| OCI Artifact | Source Path | Responsibility |
| :--- | :--- | :--- |
| `oci://ghcr.io/xnok/manifests/kubernetes/fleet/<cluster>` | `kubernetes/fleet/<cluster>/` | Cluster-specific `FluxInstance`, `OCIRepository` sources, `Kustomization`s, `values/*.values.yaml`, and secrets/configs (`ExternalSecret`, `ClusterSecretStore`). |
| `oci://ghcr.io/xnok/manifests/kubernetes/infra-addons` | `kubernetes/infra-addons/` | Shared EKS-style catalog of Kustomize `Component`s (`cert-manager`, `openziti`, `kyverno`, `external-secrets`, `external-dns`), base `HelmRepository` objects, and safe defaults. |

### The "AWS Addon" Golden Rules
1. **Zero leaky patches in fleet:** Fleet `1-kustomize.yaml` must **never** carry inline RFC 6902 JSON patches or `postRenderers` against internal controller resources. Configuration passes strictly through values files or CRDs.
2. **OPA-enforced boundary (`policies/kubernetes/allowed_addon_resources.rego`):** `infra-addons` may only contain controller primitives (`Namespace`, `HelmRepository`, `HelmRelease`, `ConfigMap`, RBAC, CRDs) unless explicitly listed in `policy-exceptions.yaml`. Workloads, `ExternalSecret`s, and cluster-specific configs belong in `fleet/`.
3. **Use real DNS hostnames, not raw IP SAN patches:** Transitioning OpenZiti ingress from raw IPs to a DNS hostname (`ziti.nokwebspace.ovh`) eliminated 59 lines of fleet JSON6902 patches and `postRenderers` because `cert-manager` populates `dnsNames` natively.

---

## 2. Values Layering & Reconciliation Patterns

### Two-Layer `valuesFrom` Rule
**Never use `spec.values` in a `HelmRelease`** if you expect per-cluster overrides — `spec.values` always wins over `valuesFrom`. Instead, put all `HelmRelease` objects in `flux-system` (`targetNamespace: <app>`) and layer `valuesFrom`:

```yaml
valuesFrom:
  - kind: ConfigMap
    name: default-<addon>-values          # Ships inside infra-addons component
  - kind: ConfigMap
    name: ${CLUSTER_NAME}-<addon>-values  # Optional cluster override in fleet/<cluster>
    optional: true
```

### Critical Flux Gotchas Learned
1. **`reconcile.fluxcd.io/watch: Enabled` must be a label, not an annotation:**
   Flux only triggers immediate HelmRelease reconciliation on `valuesFrom` ConfigMap edits when `reconcile.fluxcd.io/watch: Enabled` is set via `generatorOptions.labels` (with `disableNameSuffixHash: true`).
2. **ConfigMap edits alone don't restart pods:**
   If a mounted controller config changes in a ConfigMap without changing the Deployment pod template hash, run `kubectl rollout restart deployment <name> -n <namespace>`.
3. **Escape shell scripts under `postBuild.substituteFrom`:**
   Flux substitutes every `${VAR}` in resources applied by a Kustomization using `postBuild` — including shell scripts inside `configMapGenerator`. Escape runtime shell variables with `$$VAR` (which renders as `${VAR}`).
4. **CRD install & `dependsOn` ordering:**
   - Enable `installCRDs: true` / `install.crds: CreateReplace` inside Helm values.
   - Declare `dependsOn: [{ name: trust-manager, namespace: flux-system }]` on `ziti-controller` (and any chart creating `Bundle` CRs) to avoid `no matches for kind "Bundle"` or webhook startup races.
5. **OCI bootstrap `FluxInstance` fields:**
   Use `kind: OCIRepository` (not `OCIArtifact`) and set `path: "."` when the CI pipeline packages the folder root directly into the OCI artifact. Private GHCR packages require `secretRef: { name: flux-system }`.

---

## 3. Local Kind CI Validation (`make k3s-test`)

- `bin/tests/flux-d2/test.sh` spins up a Kind cluster + local OCI registry (`localhost:5000`), pushes `fleet/kind` and `infra-addons`, installs Flux Operator via Helm, bootstraps `FluxInstance`, and waits on `HelmRelease` and `Job` readiness (`cert-manager`, `trust-manager`, `ziti-controller`, `ziti-router-enroll`, `ziti-router`, `keycloak`, ESO, ExternalDNS).

---

## 4. Multi-Tenancy & 2027 Marketplace Primitives

- **SA Impersonation & Staged GC:** Multi-tenant child `Kustomization`s set `spec.serviceAccountName` and `spec.targetNamespace` rather than mixing platform envelopes and tenant workloads in one Kustomize build. `ResourceSet` deletes child `Kustomization`s before deleting the impersonated `ServiceAccount`/`Namespace`, avoiding `Terminating` deadlocks.
- **`ResourceSetInputProvider`:** Discovers versions/inputs (static config, `OCIArtifactTag`, GitHub releases) to feed dynamic catalog deployments.
- **`ResourceSet`:** Templates opinionated multi-resource graphs (verified `OCIRepository`, PSS `Namespace`, RBAC, OpenZiti exposure) from minimal user inputs.
- **`ArtifactGenerator` & `ExternalArtifact`:** `ArtifactGenerator` (`source.extensions.fluxcd.io/v1beta1`) composes multi-source manifests in-cluster and emits `ExternalArtifact`s; also the key 2027 glue candidate for bridging hydrated configs and `tofu-controller` outputs into Flux `Kustomization` reconciliation.

## References

- [Flux D2 GitOps Docs](../../website/content/en/docs/kubernetes/k4.flux_d2_gitops.md)
- [Platform Add-ons & Identity Docs](../../website/content/en/docs/kubernetes/k6.infra_addons.md)
- [Flux Operator Documentation](https://fluxcd.controlplane.io/)
