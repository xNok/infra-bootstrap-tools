# Migrating from `openziti-jobs` to `openziti-operator`

Both Kustomize components share `components/openziti` (`namespace` + `ziti-controller` HelmRelease) and **must not be enabled together on the same cluster**—they manage the same OpenZiti entities (`ziti-router`, external JWT signers) and will conflict.

- **Active by default on `k3s`**: `../components/openziti-jobs`
- **Validated on `kind` CI**: `../components/openziti-operator`

Choose one of the two cutover paths below when migrating an existing cluster (e.g., `kubernetes/fleet/k3s`).

---

## Guardrails (Apply to Both Paths)

1. **Always set `deletionPolicy: Orphan`** on `ZitiRouter`, `ZitiJwtSigner`, `ZitiApp`, and `ZitiIdentity` manifests. The operator defaults to `Delete` in `v1alpha1`, so omitting `Orphan` allows a Flux prune or manifest edit to delete live Ziti entities.
2. **Keep `ziti-controller` managed by Helm**: `components/openziti` owns the controller installation; `openziti-operator` only reconciles Ziti resources over the Edge Management API.
3. **`ZitiJwtSigner` requires `https://` for JWKS**: CRD CEL validation enforces `^https://` on `spec.keys.jwksEndpoint.url`.
   - **Auth0 (K3s production)**: works directly via `jwksEndpoint` (see [`auth0-jwt-signer.yaml`](./auth0-jwt-signer.yaml)).
   - **Local Keycloak (Kind)**: `http://keycloak.keycloak.svc.cluster.local/...` will be rejected unless Keycloak serves HTTPS or `spec.keys.certPEM` is used.

---

## Path A: Replace & Re-register (Recommended for Simplicity)

Best when a brief router reconnect window is acceptable. Single-manifest steady state (`managementPolicy: Manage`) with no temporary Kustomize patches.

1. **Suspend or remove the legacy `ziti-router` workload & entities on the cluster**:
   ```sh
   # Remove the HelmRelease & enrollment secret created by openziti-jobs
   kubectl -n flux-system delete helmrelease ziti-router --ignore-not-found
   kubectl -n openziti delete secret ziti-router-enrollment --ignore-not-found
   kubectl -n openziti delete job ziti-router-enroll ziti-ext-jwt-config --ignore-not-found

   # Delete the old router and signer inside the Ziti controller so Manage can recreate them cleanly
   kubectl -n openziti exec deploy/openziti-ziti-controller -- \
     ziti edge delete edge-router ziti-router || true
   kubectl -n openziti exec deploy/openziti-ziti-controller -- \
     ziti edge delete ext-jwt-signer auth0 || true
   kubectl -n openziti exec deploy/openziti-ziti-controller -- \
     ziti edge delete auth-policy auth0-auth || true
   ```
2. **Switch the cluster fleet component** in `kubernetes/fleet/k3s/infra-addons/1-kustomize.yaml`:
   ```yaml
   components:
     - ../components/cert-manager
     - ../components/openziti
     - ../components/openziti-operator
   ```
3. **Add `ZitiConnection`, `ZitiRouter`, and Auth0 `ZitiJwtSigner` in Layer 2 (`kubernetes/fleet/k3s/infra-config/`)**:
   - Follow the `kubernetes/fleet/kind/infra-config/` pattern (`Kustomization/infra-config` with `dependsOn: [infra-addons]`) so cluster-specific CRs live in the fleet layer rather than `infra-addons`.
   - Include [`auth0-jwt-signer.yaml`](./auth0-jwt-signer.yaml) if using Auth0 on `k3s`.
4. **Verify**:
   ```sh
   kubectl get ztconn,ztrouter,ztjwt -A
   ```
   Wait for `ZitiConnection/default` (`Connected=True`) and `ZitiRouter/ziti-router` (`Ready=True`).

---

## Path B: In-Place `Adopt` Migration (Zero Downtime)

Best when you want `openziti-operator` to take over an existing live `ziti-router` HelmRelease and existing Auth0 signer without recreating identities or disconnecting active tunnels.

1. **Remove only the one-shot Jobs** (leave `helmrelease/ziti-router` and its PVC/enrollment intact):
   ```sh
   kubectl -n openziti delete job ziti-router-enroll ziti-ext-jwt-config --ignore-not-found
   ```
2. **Apply the operator with `Adopt` mode**:
   - Switch `kubernetes/fleet/k3s/infra-addons/1-kustomize.yaml` from `../components/openziti-jobs` to `../components/openziti-operator`.
   - Apply [`adopt-router-patch.yaml`](./adopt-router-patch.yaml) so `ZitiRouter/ziti-router` uses `managementPolicy: Adopt` and omits `spec.deployment` (letting the existing `ziti-router` HelmRelease keep running untouched).
   - For Auth0, set `managementPolicy: Adopt` on [`auth0-jwt-signer.yaml`](./auth0-jwt-signer.yaml) so it adopts the existing `auth0` signer.
3. **Verify ownership tags were added without recreating entities**:
   ```sh
   kubectl get ztconn,ztrouter,ztjwt -A
   kubectl describe ztrouter ziti-router
   ```
   Confirm `Enrolled=True`, `Online=True`, and `Ready=True`.
4. **Optional follow-up cleanup**:
   - Once satisfied, you can either keep `helmrelease/ziti-router` managed separately with `adopt-router-patch.yaml`, or cut the router pod over to `ZitiRouter.spec.deployment` during a maintenance window by deleting `helmrelease/ziti-router` and removing the patch.
