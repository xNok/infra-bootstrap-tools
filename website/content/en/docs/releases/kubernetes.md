---
title: "Kubernetes & GitOps Releases"
slug: kubernetes
description: "Release history for kubernetes-apps, kubernetes-fleet, and kubernetes-infra-addons."
tags:
  - releases
  - changelog
  - kubernetes
---

> **Package:** `infra-bootstrap-tools-kubernetes` · **Current Version:** `0.1.0` · **Tag Format:** `kubernetes-*@<version>`

| Property | Value |
| :--- | :--- |
| **Package Name** | `infra-bootstrap-tools-kubernetes` |
| **Current Version** | `0.1.0` |
| **Publish Target** | GHCR Flux OCI Artifacts (`oci://ghcr.io/xnok/manifests/kubernetes/*`) |
| **Release Signing** | Cosign keyless OCI signature |

## Component Versions

| Component | Version | Changelog |
| :--- | :--- | :--- |
| `kubernetes-apps` | `0.3.0` | Available below |
| `kubernetes-fleet` | `0.1.0` | No entries yet |
| `kubernetes-infra-addons` | `0.5.0` | Available below |

## Changelog

_No releases published yet (initial tracked version `0.1.0`)._

## Component Changelogs

<details>
<summary><code>kubernetes-apps@0.3.0</code></summary>


#### 0.3.0

##### Minor Changes

- c2d100a: Upgrade KubeOpenCode to the `xNok/kubeopencode` fork (`0.2.0` Helm chart from `oci://ghcr.io/xnok/helm-charts`, `ghcr.io/xnok/kubeopencode:latest` controller/server images, and `ghcr.io/xnok/kubeopencode-agent-*` OpenCode 2.x agent images).

#### 0.2.4

##### Patch Changes

- 7d70484: Add OpenCode Go provider (`OPENCODE_API_KEY`) and Google Generative AI (`GOOGLE_GENERATIVE_AI_API_KEY`) credentials to tenant agent templates.
- 42069b7: Migrate KubeOpenCode fleet and tenant agent templates to the Single Router Key pattern (`OPENCODE_API_KEY` only) routed through OpenCode AI Gateway, removing direct Google API secrets from Kubernetes.

#### 0.2.3

##### Patch Changes

- a27cc6f: add kubeopencode-agent runtime ServiceAccount and scoped RBAC to ResourceSet factory, and configure tenant namespace Pod Security Standard enforcement to baseline

#### 0.2.2

##### Patch Changes

- ed0f857: feat(tenants): wire live GitHub App bot identity and fix AgentTemplate extraEnv schema

#### 0.2.1

##### Patch Changes

- 9b08d8c: Update `palette-agent` model default from `anthropic/claude-3-7-sonnet` to `google/gemini-flash-lite-latest`.

#### 0.2.0

##### Minor Changes

- bf4713d: Introduce shared `kubernetes-apps` catalogue including KubeOpenCode platform controller and Palette UX & Accessibility Agent.

</details>

<details>
<summary><code>kubernetes-infra-addons@0.5.0</code></summary>


#### 0.5.0

##### Minor Changes

- 48424bc: Add Kyverno and Kyverno Policies as cluster addons:
  - Added `components/kyverno` providing Kyverno (v3.9.2) and Kyverno Policies (v3.9.2) HelmReleases.
  - Configured default values and per-cluster overrides with Flux watch annotations.
  - Integrated Kyverno addon into `kind` and `k3s` fleet configurations.
  - Added verification for Kyverno and Kyverno Policies in `bin/tests/flux-d2/test.sh`.

#### 0.4.1

##### Patch Changes

- e8002f1: Fix ESO 1Password SDK memory limits, pin ExternalDNS to v0.20.0 for EndpointSlices and in-tree DigitalOcean provider, and update secret naming convention to `{consumer}_{resource server}_{what}`.

#### 0.4.0

##### Minor Changes

- a9c417c: feat(addons): introduce External Secrets Operator (1Password SDK) and ExternalDNS (DigitalOcean)

  - kubernetes-infra-addons:
    - Add generic `components/external-secrets` addon tracking upstream `external-secrets` chart with pure operator definitions.
    - Add generic `components/external-dns` addon tracking upstream `kubernetes-sigs/external-dns` chart.
    - Configure `fleet/k3s` with `ClusterSecretStore/onepassword` (onepasswordSDK), `ExternalSecret/digitalocean-dns`, and pure values for DigitalOcean provider.
    - Maintain 0 Kustomize patches and 0 postRenderers across fleet and addon definitions.
    - Add OPA Conftest policy (`policies/kubernetes/allowed_addon_resources.rego`) and `policy-exceptions.yaml` to strictly enforce controller-only resources in infra-addons.
    - Sized baseline resource requests and limits for small clusters/CI across all generic addon defaults, and brought `fleet/kind` and the Kind integration test suite to full parity.
    - Expand Kind integration test suite with functional ESO secret synchronization and ExternalDNS service discovery verification, and add BATS test coverage for the Nix kubeztl derivation.
  - ansible-role-k3s-flux-bootstrap:
    - Replace direct DigitalOcean REST API record creation with in-cluster secret management.
    - Ensure `external-secrets` namespace and inject `Secret/onepassword-service-account` from 1Password service account token.
    - Enrich `cluster-env` ConfigMap with `ONEPASSWORD_VAULT` for dynamic postBuild substitution.

##### Patch Changes

- a9c417c: Standardize OpenZiti ingress and package kubeztl:
  - Standardize OpenZiti controller and router on DNS hostname (`ziti.nokwebspace.ovh`) via ExternalDNS and cert-manager, eliminating fleet-level Kustomize patches.
  - Remove un-substituted k3s-ziti-\*-values ConfigMap generators from root kustomization.
  - Package kubeztl (zitified kubectl) derivation in Nix with OpenZiti SDK session caching patch and smart defaults.

#### 0.3.0

##### Minor Changes

- 3be8bf2: feat(openziti): configure dynamic external ingress, zero-trust k3s access, and secure-by-default infra-addons architecture

  - kubernetes-infra-addons:
    - Decouple workloads and cluster configuration without Kustomize overlays.
    - Set controller client API and router edge listeners to secure-by-default `ClusterIP`.
    - Fix Flux watch labels (`reconcile.fluxcd.io/watch=Enabled`) in `generatorOptions`.
    - Remove hardcoded credentials from Keycloak manifests, switching to `secretKeyRef`.
    - Clean mock test realm and dummy users from component manifests, moving test fixtures into Kind fleet.
    - Structure component assets into dedicated `scripts/`, `values/`, and `data/` directories.
    - Mount Keycloak realm import directory directly instead of subPath for resilient optional imports.
  - ansible-role-k3s-flux-bootstrap:
    - Add `cluster-env` ConfigMap generation with `ROUTER_ADVERTISED_HOST` for dynamic GitOps postBuild substitution.
  - ansible-role-k3s-os-hardening:
    - Configure UFW rule for OpenZiti client API port (1280/tcp) while ensuring direct K3s API port (6443) remains unexposed.
  - ansible-role-k3s-server:
    - Document and maintain `k3s_server_openziti_bind_address` default at `0.0.0.0` for multi-node agent joins, supporting `127.0.0.1` override for single-node loopback.

#### 0.2.0

##### Minor Changes

- af6e8d6: Improve K3s / Flux Bootstrap support: add Flux CLI installation task, update OCI sync URL to the new fleet path format (`oci://…/kubernetes/fleet/<cluster>`), change `k3s_flux_bootstrap_cluster_name` default to `k3s`, and update `k3s_server_kubeconfig_mode` default to `644`. Add initial Kubernetes infra-addons fleet configuration with cert-manager, trust-manager, OpenZiti controller and router.

</details>

