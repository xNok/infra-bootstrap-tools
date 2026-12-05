---
title: "Docker Stacks Releases"
slug: stacks
description: "Release history for Docker Compose stacks (n8n, openziti, prefect)."
tags:
  - releases
  - changelog
  - stacks
---

> **Package:** `infra-bootstrap-tools-stacks` · **Current Version:** `1.0.4` · **Tag Format:** `infra-bootstrap-tools-stacks@<version>`

| Property | Value |
| :--- | :--- |
| **Package Name** | `infra-bootstrap-tools-stacks` |
| **Current Version** | `1.0.4` |
| **Publish Target** | GitHub Releases (individual and bundled `.zip` archives) |
| **Release Signing** | Cosign keyless blob signature (`.zip.sigstore.json`) |

## Component Versions

| Component | Version | Changelog |
| :--- | :--- | :--- |
| `docker-stack-n8n` | `0.0.3` | Available below |
| `docker-stack-openziti` | `0.1.0` | Available below |
| `docker-stack-prefect` | `0.0.2` | Available below |

## Changelog


### 1.0.4

#### Patch Changes

- 3a7a5fd: bump patches to test the new release process, no changes
- Updated dependencies [3a7a5fd]
  - docker-stack-n8n@0.0.3

### 1.0.3

#### Patch Changes

- 03e7a8c: Test changeset for stacks package release workflow
- Updated dependencies [b0f7b0f]
  - docker-stack-openziti@0.1.0

### 1.0.2

#### Patch Changes

- cbe3e08: Add new Prefect stack for workflow orchestration and agent deployment. The stack includes:
  - Prefect server with PostgreSQL database backend
  - MCP Hub integration for agent communication
  - Local Docker Compose configuration for development and testing
- Updated dependencies [cbe3e08]
  - docker-stack-prefect@0.0.2

### 1.0.1

#### Patch Changes

- Updated dependencies [5eff9e4]
  - docker-stack-openziti@0.0.2
  - docker-stack-n8n@0.0.2

## Component Changelogs

<details>
<summary><code>docker-stack-n8n@0.0.3</code></summary>


#### 0.0.3

##### Patch Changes

- 3a7a5fd: bump patches to test the new release process, no changes

#### 0.0.2

##### Patch Changes

- 5eff9e4: Initial versioning for stacks

  Experimenting with [changesets](https://github.com/changesets/changesets), adding versioning to pretty much everything

</details>

<details>
<summary><code>docker-stack-openziti@0.1.0</code></summary>


#### 0.1.0

##### Minor Changes

- b0f7b0f: Add Keycloak and SPIRE stacks for Docker Swarm deployment with rclone persistence

  **New Stacks:**

  - `spire-stack.yml` - SPIRE server with rclone-backed storage, global agents
  - `keycloak-stack.yml` - OIDC provider with PostgreSQL, externalized secrets
  - `openziti-stack.yml` - Enhanced OpenZiti with SPIFFE auto-enrollment

  **Local Development:**

  - `.local.yaml` variants for all stacks for quick testing with `ibt stacks run`

  **Bootstrap Service:**

  - Custom Docker image published to GitHub Container Registry
  - Automated SPIRE registration, Keycloak OIDC, and CA binding

  **Key Features:**

  - Persistent storage via rclone driver syncing to DigitalOcean Spaces
  - SPIRE provides cryptographic workload identity
  - Keycloak provides external OIDC for human users
  - All credentials moved to Docker Swarm secrets
  - Comprehensive documentation in `docs/` folder

#### 0.0.2

##### Patch Changes

- 5eff9e4: Initial versioning for stacks

  Experimenting with [changesets](https://github.com/changesets/changesets), adding versioning to pretty much everything

</details>

<details>
<summary><code>docker-stack-prefect@0.0.2</code></summary>


#### 0.0.2

##### Patch Changes

- cbe3e08: Add new Prefect stack for workflow orchestration and agent deployment. The stack includes:
  - Prefect server with PostgreSQL database backend
  - MCP Hub integration for agent communication
  - Local Docker Compose configuration for development and testing

#### 0.0.1

##### Patch Changes

- Initial release of Prefect stack with local Docker Compose setup
- Includes Prefect server with PostgreSQL backend
- Includes MCP Hub for agent communication
- Provides documentation and usage examples

</details>

