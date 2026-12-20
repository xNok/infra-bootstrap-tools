# `k3s` Layer 2 Infrastructure Configuration (`infra-config`)

Cluster-specific custom resources for addons installed in Layer 1 (`infra-addons`). Reconciled by `Kustomization/infra-config` (`dependsOn: [infra-addons]`), so CRDs are guaranteed to exist before any CR is applied.

## Contents

- `manifests/openziti/` — **active**: `ZitiConnection/default`, ExternalDNS-annotated `Service/ziti-router` (preserved untouched by `openziti-operator`), and `ZitiRouter/ziti-router` (`managementPolicy: Manage`, `deletionPolicy: Orphan`, OpenZiti `2.0.8`).
- `manifests/oidc/` — **staged (commented out)**: IdP-agnostic `ZitiJwtSigner/oidc` and `ZitiAuthPolicy/oidc-auth` driven by `flux-system/cluster-env`.

---

## One-Time `k3s` Cutover Checklist (`openziti-jobs` -> `openziti-operator`)

1. Back up the `openziti-ziti-controller` PVC (`bbolt` database).
2. Remove the legacy Jobs, enrollment Secret, and router entity so `ZitiRouter` (`Manage`) can recreate and enroll it cleanly on OpenZiti `2.0.8`:
   ```sh
   kubectl -n openziti delete job ziti-router-enroll ziti-ext-jwt-config --ignore-not-found
   kubectl -n openziti delete secret ziti-router-enrollment --ignore-not-found
   kubectl -n openziti exec deploy/openziti-ziti-controller -- ziti edge delete edge-router ziti-router
   ```
   *(If any manually created Bind policies referenced `@ziti-router` directly instead of a role attribute, re-bind them once the new router is up, or migrate them to `ZitiApp` CRs.)*
3. Merge and reconcile Flux:
   ```sh
   flux reconcile kustomization flux-system --with-source
   flux reconcile kustomization infra-addons --with-source
   flux reconcile kustomization infra-config
   ```
4. Verify:
   ```sh
   kubectl get ztconn,ztrouter
   kubectl -n openziti get pods,svc
   ```

---

## Enabling Generic OIDC (`ZitiJwtSigner` + `ZitiAuthPolicy`)

### 1. Secrets Required
**None.** OpenZiti only verifies JWT signatures against your IdP's **public HTTPS JWKS endpoint**. No client secret or private key is stored in Kubernetes.

*(You do still configure the OIDC application/client and API audience inside your IdP — e.g., Auth0 or Keycloak — so users can obtain JWTs with the matching `iss`, `aud`, and claim.)*

### 2. ConfigMap Keys (`flux-system/cluster-env`)

| Key | Required | Default | Description |
| :--- | :---: | :--- | :--- |
| `OIDC_ISSUER` | Yes | — | Exact `iss` claim in tokens issued by your IdP. |
| `OIDC_JWKS_ENDPOINT` | Yes | — | Public JWKS URL. **Must start with `https://`** (enforced by `ZitiJwtSigner` CRD validation). |
| `OIDC_AUDIENCE` | Yes | — | Exact `aud` claim configured for OpenZiti in your IdP. |
| `OIDC_CLAIMS_PROPERTY` | No | `email` | JWT claim matched to the OpenZiti identity's `externalId`. |

#### Provider Examples

| Key | Auth0 | Keycloak |
| :--- | :--- | :--- |
| `OIDC_ISSUER` | `https://<tenant>.<region>.auth0.com/` | `https://auth.example.com/realms/ziti` |
| `OIDC_JWKS_ENDPOINT` | `https://<tenant>.<region>.auth0.com/.well-known/jwks.json` | `https://auth.example.com/realms/ziti/protocol/openid-connect/certs` |
| `OIDC_AUDIENCE` | `https://ziti.nokwebspace.ovh` *(or your Auth0 API identifier)* | `openziti` |
| `OIDC_CLAIMS_PROPERTY` | `email` | `email` |

### 3. Switch It On

1. Add the keys to `flux-system/cluster-env`:
   ```sh
   kubectl -n flux-system patch configmap cluster-env --type merge -p '{
     "data": {
       "OIDC_ISSUER": "https://<issuer>",
       "OIDC_JWKS_ENDPOINT": "https://<jwks-url>",
       "OIDC_AUDIENCE": "<audience>",
       "OIDC_CLAIMS_PROPERTY": "email"
     }
   }'
   ```
2. Uncomment `- oidc` in [`manifests/kustomization.yaml`](./manifests/kustomization.yaml) and commit to Git.
3. Verify:
   ```sh
   kubectl get ztjwt,zitiauthpolicy -A
   ```
4. Assign identities to the `oidc-auth` policy and set each identity's `externalId` to match its `OIDC_CLAIMS_PROPERTY` value (e.g., email address).
