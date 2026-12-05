---
title: "Ansible Collection Releases"
slug: ansible
description: "Release history and role changelogs for ansible-collection-infra-bootstrap-tools."
tags:
  - releases
  - changelog
  - ansible
---

> **Package:** `ansible-collection-infra-bootstrap-tools` · **Current Version:** `1.2.2` · **Tag Format:** `ansible-collection-infra-bootstrap-tools@<version>`

| Property | Value |
| :--- | :--- |
| **Package Name** | `ansible-collection-infra-bootstrap-tools` |
| **Current Version** | `1.2.2` |
| **Publish Target** | Ansible Galaxy (`xnok.infra_bootstrap_tools`) & GitHub Releases (`.tar.gz`) |
| **Release Signing** | Cosign keyless blob signature (`.tar.gz.sigstore.json`) |

## Component Versions

| Component | Version | Changelog |
| :--- | :--- | :--- |
| `ansible-role-docker` | `0.0.2` | Available below |
| `ansible-role-docker-swarm-app-caddy` | `0.0.1` | No entries yet |
| `ansible-role-docker-swarm-app-portainer` | `0.0.1` | No entries yet |
| `ansible-role-docker-swarm-controller` | `0.0.1` | No entries yet |
| `ansible-role-docker-swarm-manager` | `0.1.0` | Available below |
| `ansible-role-docker-swarm-node` | `0.1.0` | Available below |
| `ansible-role-docker-swarm-plugin-rclone` | `0.0.1` | No entries yet |
| `ansible-role-k3s-agent` | `0.1.2` | Available below |
| `ansible-role-k3s-flux-bootstrap` | `0.4.1` | Available below |
| `ansible-role-k3s-os-hardening` | `0.2.0` | Available below |
| `ansible-role-k3s-server` | `0.1.4` | Available below |
| `ansible-role-terraform-aws` | `0.1.0` | Available below |
| `ansible-role-terraform-digitalocean` | `0.2.0` | Available below |
| `ansible-role-terraform-gcp` | `0.3.0` | Available below |
| `ansible-role-utils-affected-roles` | `0.0.3` | Available below |
| `ansible-role-utils-rotate-docker-configs` | `0.0.1` | No entries yet |
| `ansible-role-utils-rotate-docker-secrets` | `0.0.1` | No entries yet |
| `ansible-role-utils-ssh-add` | `0.0.1` | No entries yet |

## Changelog


### 1.2.2

#### Patch Changes

- e8002f1: Fix ESO 1Password SDK memory limits, pin ExternalDNS to v0.20.0 for EndpointSlices and in-tree DigitalOcean provider, and update secret naming convention to `{consumer}_{resource server}_{what}`.
- Updated dependencies [e8002f1]
  - ansible-role-k3s-flux-bootstrap@0.4.1

### 1.2.1

#### Patch Changes

- Updated dependencies [a9c417c]
  - ansible-role-k3s-flux-bootstrap@0.4.0

### 1.2.0

#### Minor Changes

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

#### Patch Changes

- Updated dependencies [3be8bf2]
  - ansible-role-k3s-flux-bootstrap@0.3.0
  - ansible-role-k3s-os-hardening@0.2.0
  - ansible-role-k3s-server@0.1.4

### 1.1.0

#### Minor Changes

- af6e8d6: Standardize Docker Swarm inventory group names: rename default group from `managers` / `nodes` to `docker_swarm_managers` / `docker_swarm_nodes` to align with the Terraform provisioning roles. Fix variable reference for join-token retrieval in the node role.
- af6e8d6: Improve K3s / Flux Bootstrap support: add Flux CLI installation task, update OCI sync URL to the new fleet path format (`oci://…/kubernetes/fleet/<cluster>`), change `k3s_flux_bootstrap_cluster_name` default to `k3s`, and update `k3s_server_kubeconfig_mode` default to `644`. Add initial Kubernetes infra-addons fleet configuration with cert-manager, trust-manager, OpenZiti controller and router.
- af6e8d6: Remove `diodonfrost.terraform` dependency from Terraform roles and switch to `community.general.terraform` module. Add configurable inventory group name variables (`*_inventory_managers_group` and `*_inventory_nodes_group`) defaulting to `docker_swarm_managers` / `docker_swarm_nodes`.

#### Patch Changes

- Updated dependencies [af6e8d6]
- Updated dependencies [af6e8d6]
- Updated dependencies [af6e8d6]
- Updated dependencies [af6e8d6]
  - ansible-role-docker-swarm-manager@0.1.0
  - ansible-role-docker-swarm-node@0.1.0
  - ansible-role-k3s-flux-bootstrap@0.2.0
  - ansible-role-k3s-server@0.1.3
  - ansible-role-terraform-aws@0.1.0
  - ansible-role-terraform-digitalocean@0.2.0
  - ansible-role-utils-affected-roles@0.0.3

### 1.0.7

#### Patch Changes

- c6087dd: Updated OpenZiti and K3s "Dark" Setup:
  - **k3s_server**: Migrated from command-line arguments to `/etc/rancher/k3s/config.yaml` for configuration. Added support for binding API only to local interfaces (dark mode).
  - **k3s_flux_bootstrap**: Fixed `FluxInstance` spec to use `kind: OCIRepository` and added `path: "."` for OCI-based bootstrap.
  - **k3s_os_hardening**: Added UFW rules to restrict K3s API access to a specific CIDR and ensure secure defaults.
  - **ansible-collection**: General updates to coordinate the new roles and configuration.

### 1.0.6

#### Patch Changes

- Updated dependencies [356cd1f]
  - ansible-role-docker@0.0.2
  - ansible-role-utils-affected-roles@0.0.2

### 1.0.5

#### Patch Changes

- 00ac27d: feat: Implement changeset release workflow for Ansible

### 1.0.4

#### Patch Changes

- Updated dependencies [1dc6cf5]
  - ansible-role-terraform-digitalocean@0.1.0

## Component Changelogs

<details>
<summary><code>ansible-role-docker@0.0.2</code></summary>


#### 0.0.2

##### Patch Changes

- 356cd1f: Optimize Docker apt package installation and fix CI linting errors in k3s and utils roles.

</details>

<details>
<summary><code>ansible-role-docker-swarm-manager@0.1.0</code></summary>


#### 0.1.0

##### Minor Changes

- af6e8d6: Standardize Docker Swarm inventory group names: rename default group from `managers` / `nodes` to `docker_swarm_managers` / `docker_swarm_nodes` to align with the Terraform provisioning roles. Fix variable reference for join-token retrieval in the node role.

</details>

<details>
<summary><code>ansible-role-docker-swarm-node@0.1.0</code></summary>


#### 0.1.0

##### Minor Changes

- af6e8d6: Standardize Docker Swarm inventory group names: rename default group from `managers` / `nodes` to `docker_swarm_managers` / `docker_swarm_nodes` to align with the Terraform provisioning roles. Fix variable reference for join-token retrieval in the node role.

</details>

<details>
<summary><code>ansible-role-k3s-agent@0.1.2</code></summary>


#### 0.1.2

##### Patch Changes

- 3a7a5fd: bump patches to test the new release process, no changes

#### 0.1.1

##### Patch Changes

- 356cd1f: Optimize Docker apt package installation and fix CI linting errors in k3s and utils roles.

#### 0.1.0

##### Minor Changes

- cf4c3dd: feat: add k3s server and agent roles

</details>

<details>
<summary><code>ansible-role-k3s-flux-bootstrap@0.4.1</code></summary>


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

#### 1.0.1

##### Patch Changes

- c6087dd: Updated OpenZiti and K3s "Dark" Setup:
  - **k3s_server**: Migrated from command-line arguments to `/etc/rancher/k3s/config.yaml` for configuration. Added support for binding API only to local interfaces (dark mode).
  - **k3s_flux_bootstrap**: Fixed `FluxInstance` spec to use `kind: OCIRepository` and added `path: "."` for OCI-based bootstrap.
  - **k3s_os_hardening**: Added UFW rules to restrict K3s API access to a specific CIDR and ensure secure defaults.
  - **ansible-collection**: General updates to coordinate the new roles and configuration.

</details>

<details>
<summary><code>ansible-role-k3s-os-hardening@0.2.0</code></summary>


#### 0.2.0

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

#### 1.0.1

##### Patch Changes

- c6087dd: Updated OpenZiti and K3s "Dark" Setup:
  - **k3s_server**: Migrated from command-line arguments to `/etc/rancher/k3s/config.yaml` for configuration. Added support for binding API only to local interfaces (dark mode).
  - **k3s_flux_bootstrap**: Fixed `FluxInstance` spec to use `kind: OCIRepository` and added `path: "."` for OCI-based bootstrap.
  - **k3s_os_hardening**: Added UFW rules to restrict K3s API access to a specific CIDR and ensure secure defaults.
  - **ansible-collection**: General updates to coordinate the new roles and configuration.

</details>

<details>
<summary><code>ansible-role-k3s-server@0.1.4</code></summary>


#### 0.1.4

##### Patch Changes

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

#### 0.1.3

##### Patch Changes

- af6e8d6: Improve K3s / Flux Bootstrap support: add Flux CLI installation task, update OCI sync URL to the new fleet path format (`oci://…/kubernetes/fleet/<cluster>`), change `k3s_flux_bootstrap_cluster_name` default to `k3s`, and update `k3s_server_kubeconfig_mode` default to `644`. Add initial Kubernetes infra-addons fleet configuration with cert-manager, trust-manager, OpenZiti controller and router.

#### 0.1.2

##### Patch Changes

- c6087dd: Updated OpenZiti and K3s "Dark" Setup:
  - **k3s_server**: Migrated from command-line arguments to `/etc/rancher/k3s/config.yaml` for configuration. Added support for binding API only to local interfaces (dark mode).
  - **k3s_flux_bootstrap**: Fixed `FluxInstance` spec to use `kind: OCIRepository` and added `path: "."` for OCI-based bootstrap.
  - **k3s_os_hardening**: Added UFW rules to restrict K3s API access to a specific CIDR and ensure secure defaults.
  - **ansible-collection**: General updates to coordinate the new roles and configuration.

#### 0.1.1

##### Patch Changes

- 356cd1f: Optimize Docker apt package installation and fix CI linting errors in k3s and utils roles.

#### 0.1.0

##### Minor Changes

- cf4c3dd: feat: add k3s server and agent roles

</details>

<details>
<summary><code>ansible-role-terraform-aws@0.1.0</code></summary>


#### 0.1.0

##### Minor Changes

- af6e8d6: Remove `diodonfrost.terraform` dependency from Terraform roles and switch to `community.general.terraform` module. Add configurable inventory group name variables (`*_inventory_managers_group` and `*_inventory_nodes_group`) defaulting to `docker_swarm_managers` / `docker_swarm_nodes`.

</details>

<details>
<summary><code>ansible-role-terraform-digitalocean@0.2.0</code></summary>


#### 0.2.0

##### Minor Changes

- af6e8d6: Remove `diodonfrost.terraform` dependency from Terraform roles and switch to `community.general.terraform` module. Add configurable inventory group name variables (`*_inventory_managers_group` and `*_inventory_nodes_group`) defaulting to `docker_swarm_managers` / `docker_swarm_nodes`.

#### 0.1.0

##### Minor Changes

- 1dc6cf5: Migrating Terraform Workflow to Github Action

  ## Experiments

  - Experimenting with [changesets](https://github.com/changesets/changesets), the aim is to have a better way to track the changelog for this monorepo. Changesets are designed for Node.js projects, but I quite like the workflow and want to see if we can have a universal changeset system.
  - Experimenting with [1Password CI/CD Integrations](https://developer.1password.com/docs/ci-cd/), I have been managing secrets with GitHub Actions, but I find it laborious. I would like to have a permanent secret management solution that can be easily integrated into any workflow. This should make running Terraform locally during the development phase much easier.
    - Introduce [composit action](https://docs.github.com/en/actions/sharing-automations/creating-actions/creating-a-composite-action) to manage loading secrets. I can't assume that everyone will be using 1password, thus I should provide the option to use good old Githb Action secret. Having to update each action seems like a pain, intead a single composite action can be reuse in the workflows to deal with this.
  - Experimenting with [Ansible Terraform module](https://docs.ansible.com/ansible/latest/collections/community/general/terraform_module.html), why have two workflow when one is enought. This should remove the need to pass environement varaible arround and make thing much easier to run for an intial setup.
    - Using the [onepassword_lookup](https://docs.ansible.com/ansible/latest/collections/community/general/onepassword_lookup.html) module managing secret becomes much easier, we can leverage the `environment` directive in the playbook define what we need. This is much better that the previous solution leveraging Github Actions Secrets, all I need new in a secret vault and the playbook handle fetching the secrets.
  - Experimenting with [boilerplate](https://github.com/gruntwork-io/boilerplate) this handy cli allows us to create folder and reduce repetitive task.

  ## Learnings

  Github Action has several option we can leverage to build the Terraform worflow when it comes to manage parallelism of different stack/workspace

  - [Reusable Workflows](https://docs.github.com/en/actions/sharing-automations/reusing-workflows)
  - [Dispatched workflows](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-workflow-runs/manually-running-a-workflow#running-a-workflow-using-the-rest-api)
  - [Composite Actions](https://docs.github.com/en/actions/sharing-automations/creating-actions/creating-a-composite-action)

  - You can't use secrets in Composite workflow directly so while it seems nice in terms of building a liabrary of automation, it's becomes much more verbose to configure. I want to find a leaner way to manager secret in a project that should not assume what stack people choose.

  - Composite action can still be used to make the workflow smaller and easier to read, and potentially reusable.

  - Terraform plan are a security hazard when it comes to securtiy, creating or manipulating secret need to be avoided at all cost event if it seems convenient to have a all in one condiguration.

</details>

<details>
<summary><code>ansible-role-terraform-gcp@0.3.0</code></summary>


#### 0.3.0

##### Minor Changes

- af6e8d6: Remove `diodonfrost.terraform` dependency from Terraform roles and switch to `community.general.terraform` module. Add configurable inventory group name variables (`*_inventory_managers_group` and `*_inventory_nodes_group`) defaulting to `docker_swarm_managers` / `docker_swarm_nodes`.

#### 0.2.0

##### Minor Changes

- 358a66b: add ansible role terraform_gcp

</details>

<details>
<summary><code>ansible-role-utils-affected-roles@0.0.3</code></summary>


#### 0.0.3

##### Patch Changes

- af6e8d6: Fix boolean type coercion in `when` conditions by adding explicit `| bool` filter, ensuring the role behaves correctly regardless of whether variables are passed as strings or native booleans.

#### 0.0.2

##### Patch Changes

- 356cd1f: Optimize Docker apt package installation and fix CI linting errors in k3s and utils roles.

</details>

