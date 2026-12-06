---
type: resource
description: Git-grounded chronological timeline of infra-bootstrap-tools from January 2021 through December 2026, anchoring architectural eras to real commits and PRs.
related_projects:
  - 2027-flux-devsecops-platform
  - cncf-landscape-a-to-z
related_areas:
  - infra-orchestration
  - developer-experience
  - security-identity
  - ai-workflow-automation
---

# Project Timeline (Git-Grounded History: 2021–2027)

This resource grounds the evolution of `infra-bootstrap-tools` directly in Git commit history so retrospectives, docs, and architectural decisions reflect what actually happened and when.

---

## Timeline Overview

| Era | Period | Core Focus | Anchor Milestones |
| :--- | :--- | :--- | :--- |
| **1. Foundations** | Jan 2021 – Dec 2023 | Docker, Caddy, Portainer, Terraform/Ansible & DevOps 101 articles | `59a3dc3` → `921cc74` → `f9d4be1` → `6e8915d` |
| **2. Classic Swarm Hardening** | Feb 2024 – Jun 2025 | Caddy ACL/auto-DNS, Stacks v1, n8n, OpenZiti v1, Hugo docs & Ansible Galaxy | `70b22ee` → `8c7467b` → `b23307c` → `0dd106f` → `382be08` |
| **3. Polyglot Releases & Agentic Wave** | Oct 2025 – Nov 2025 | Changesets, MCP templates, Pydantic AI, Prefect + MCP Hub, SPIRE/Keycloak & Blog | `d7a0c9d` → `d0a5628` → `624cefd` → `cbe3e08` → `c0c4906` |
| **4. Nix, PARA & Dark K3s / Flux D2 Shift** | Jan 2026 – Oct 2026 | Nix Flakes, PARA docs, K3s Ansible roles, Flux D2 OCI, `bin/ci/` + Bats, Conftest OPA | `98f8c05` → `cf4c3dd` → `c6087dd` → `53d5534` → `2f9bb43` |
| **5. Live Dark K3s, KubeOpenCode & Cleanup** | Nov 2026 – Dec 2026 | OpenZiti ingress, `kubeztl`, ESO, KubeOpenCode, Kyverno + Policy Reporter, `ResourceSet`, Winter Cleanup | `3be8bf2` → `bf4713d` → `48424bc` → `af9a7e4` → `b72cfaf` |
| **6. 2027 Horizon** | 2027 | Portainer-inspired DevSecOps platform on Flux (`ResourceSet`, `ExternalArtifact`, `tofu-controller`, SLSA) | [`2027-flux-devsecops-platform`](../1-projects/2027-flux-devsecops-platform.md) |

---

## Era 1: Foundations — Docker, Caddy, Portainer & DevOps 101 (Jan 2021 – Dec 2023)

- **`2021-01-16` (`59a3dc3`):** Initial commit; quickly followed by Docker installation (`01e7a45`), Caddy + Let's Encrypt staging (`169b5dd`), and **Portainer** (`921cc74`, `2021-02-08`).
- **`2022-02` – `2022-08`:** Content & IaC pipeline foundation: Vagrant + Docker Swarm article (`a52085d`), DigitalOcean & AWS Terraform provisioning (`8b2321f`, `dabed3c`), Terraform-generated Ansible inventories (`f9d4be1`), GitHub Environments via Terraform (`aa4ebd3`), and a dedicated Ansible `portainer` role (`02f3bf7`).
- **`2023-06` – `2023-12`:** Docker Swarm manager/node role split (`e85b147`), custom Caddy Docker image published via GHCR (`d19ee34`, `6e8915d`).

---

## Era 2: Hardening the Classic Swarm Stack — Caddy Auth/DNS, Stacks v1, n8n, OpenZiti & Ansible Galaxy (Feb 2024 – Jun 2025)

- **`2024-02` – `2024-03`:** Portainer routed behind Caddy with ACL/admin auth (`70b22ee`, `bd04622`, `944c1dc`), plus early Cosign signing on Caddy images (`9ad7d71`).
- **`2024-07` – `2024-10`:** **Stacks v1** (`8c7467b`), Caddy DigitalOcean auto-DNS (`72091e9`), PR-lock GitHub Action (`9fd35bf`), and Terraform Cloud module split (`88ce0c5`).
- **`2025-02` – `2025-03`:** First **OpenZiti** Swarm stack (`b23307c`), Rclone Docker volume plugin (`7b5e7c6`), **n8n** Caddy/stack automation (`0dd106f`, `d8b85ca`), and local stack install script (`ee728c4`).
- **`2025-04` – `2025-06`:** Ubuntu 24.04 baseline (`9046d62`), Hugo documentation site expansion (`b41242f`, `cd10bf1`), `terraform_aws` role (`dfc8b2b`), and **Ansible Galaxy Collection** publishing (`382be08`, `d9e005f`).

---

## Era 3: Polyglot Releases & The Agentic Wave — Changesets, MCP Hub, Pydantic AI, Prefect & Blog (Oct 2025 – Nov 2025)

- **`2025-10`:** MCP server templates for Portainer (`d7a0c9d`), **Changesets** monorepo versioning (`d0a5628`, `5eff9e4`), Jules OpenAPI schema (`114ab82`), Terraform registry modules (`8019238`), and dynamic `ibt` bash completion (`f2b37d0`).
- **`2025-11`:**
  - Multi-domain Changesets release workflows for Ansible, Python, and Stacks (`00ac27d`, `03e7a8c`).
  - **Pydantic AI** Jules agent (`624cefd`) and **Prefect + MCP Hub** stack & workflow orchestration (`cbe3e08`, `6eec491`).
  - Keycloak + SPIRE Swarm stacks with Rclone persistence (`b0f7b0f`).
  - **Hugo Blog** launched on GitHub Pages (`c0c4906`).

---

## Era 4: Hermetic Tooling & The Dark K3s / Flux D2 Shift (Jan 2026 – Oct 2026)

- **`2026-01`:** **Nix** managed environments (`98f8c05`), **PARA** Docs-as-Code staging workflow (`752e13a`, `2198efb`), and **first K3s Ansible roles & playbook** (`cf4c3dd`).
- **`2026-02`:** **Ansible Dark K3s + OpenZiti** bootstrap (`c6087dd`).
- **`2026-04` – `2026-06`:** **Flux D2 OCI** architecture adopted (`53d5534`), `infra-addons` OCI publishing (`c9acb28`), OpenZiti router enrollment CI validation (`96267a7`), Auth0/Keycloak External JWT Signers (`ab41bb9`), and refactoring inline workflow bash into `bin/ci/` + **Bats** tests (`ebfd21c`–`b6021b1`).
- **`2026-08` – `2026-10`:** Migrated CI workflows to **Nix shells** (`8d8dc64`), added automated **Conftest/OPA** CI policy checks (`2f9bb43`, `b5b844b`), pinned third-party Actions to full SHAs (`40a930f`), and evaluated **Flox** (`f7f03f2`).

---

## Era 5: Production Dark K3s, KubeOpenCode, Kyverno & Winter Cleanup (Nov 2026 – Dec 2026)

- **`2026-11`:**
  - Live Dark K3s dynamic OpenZiti ingress (`3be8bf2`), `kubeztl` Nix package (`a9c417c`), and live ESO 1Password + ExternalDNS v0.20.0 (`e8002f1`).
  - **KubeOpenCode** installed on K3s (`bf4713d`) and **Kyverno + Kyverno Policies** added to `infra-addons` (`48424bc`).
  - CI runner minute optimizations & full Conftest policy suite (`0cb070e`).
  - **Flux `ResourceSet` tenant factory** with SA impersonation, live GitHub App credentials, and PSS baseline (`af9a7e4`, `ed0f857`, `a27cc6f`), decommissioning `palette-agent` (`95e2615`), Single Router Key (`42069b7`), and CNCF Landscape A-to-Z strategy (`d9b33fe`).
- **`2026-12`:**
  - Root README refresh around Deliverables and Dual-Orchestration tracks (`a74f56e`).
  - Upgraded to **`xNok/kubeopencode` 0.2.0 fork** (`c2d100a`) and exposed **Kyverno Policy Reporter UI** on OpenZiti (`0eeb307`).
  - **Winter Cleanup**, domain release pages, and **Cosign release signing** (`b72cfaf`).
  - **2027 PARA distillation reset** (`7d9118d`).

---

## Era 6: 2027 Horizon

See [`2027-flux-devsecops-platform`](../1-projects/2027-flux-devsecops-platform.md) for the four bounded 2027 exploration spikes (SLSA/OCI verification, Flux `ResourceSet` Marketplace, `tofu-controller` + `ExternalArtifact` glue, and Zero-Trust Operational UI + Boilerplate + Agent Skills).
