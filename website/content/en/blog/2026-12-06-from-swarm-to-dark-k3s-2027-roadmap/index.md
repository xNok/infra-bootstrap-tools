---
title: "From Docker Swarm & Portainer to Dark K3s: The 2021–2026 Evolution of infra-bootstrap-tools and Our 2027 Roadmap"
date: 2026-12-06
author: xNok
draft: false
summary: "A git-grounded timeline retrospective of infra-bootstrap-tools—from Docker, Caddy, Portainer, and n8n (2021–2025), through the late-2025 Prefect/Pydantic AI agentic wave, to Dark K3s with Flux OCI, OpenZiti, Kyverno, and KubeOpenCode (2026)—and what we plan to explore in 2027."
tags:
  - Retrospective
  - Kubernetes
  - FluxCD
  - Zero-Trust
  - DevSecOps
  - Ansible
  - Roadmap
---

# From Docker Swarm & Portainer to Dark K3s: The 2021–2026 Evolution of `infra-bootstrap-tools` and Our 2027 Roadmap

Every long-lived side project eventually reaches a moment where its past experiments start competing with its future direction. Looking back through five years of Git history in [`infra-bootstrap-tools`](https://github.com/xNok/infra-bootstrap-tools) — from the initial Docker & Caddy commits in **January 2021** all the way to a **Dark K3s** cluster running **Flux Operator, OpenZiti, Kyverno, and KubeOpenCode** in **December 2026** — I just wrapped a Winter Cleanup and full PARA reset for **2027**.

Grounded directly in our commit history, here is the real timeline of how this project evolved, what worked (and what didn't), and **what I anticipate exploring in 2027 — and how far I plan to go**.

---

## The Git-Grounded Timeline (2021–2027)

| Era | Dates | Core Stack | What Drove It & What Survived |
| :--- | :--- | :--- | :--- |
| **1. Foundations** | Jan 2021 – Dec 2023 | Docker, **Caddy**, **Portainer**, Vagrant, Terraform, Ansible | Cheap VPS & DevOps 101 articles. Established our Terraform + Ansible + Swarm + Portainer baseline. |
| **2. Classic Swarm Hardening** | Feb 2024 – Jun 2025 | Caddy ACL/auto-DNS, Stacks v1, **n8n**, **OpenZiti v1**, **Ansible Galaxy**, Hugo Docs | Hardened the Swarm stack (`stacks/`), added `n8n` & OpenZiti stacks, launched Hugo docs, and published `xnok.infra_bootstrap_tools` on Galaxy. |
| **3. Polyglot Releases & Agentic Wave** | Oct 2025 – Nov 2025 | **Changesets**, MCP templates, **Pydantic AI**, **Prefect + MCP Hub**, SPIRE/Keycloak, `ibt`, Blog | Monorepo release automation + moving past `n8n` into Python agent workflows. `ibt` and `agentic/` later retired/superseded; Changesets stayed. |
| **4. Nix, PARA & Dark K3s / Flux D2 Shift** | Jan 2026 – Oct 2026 | **Nix Flakes**, PARA, **K3s Ansible roles**, **Flux D2 OCI**, `bin/ci/` + Bats, **Conftest/OPA** | Replaced bash setup scripts with Nix, adopted Flux D2 OCI + Kind CI, and locked CI security with Conftest OPA policies. |
| **5. Live Dark K3s, KubeOpenCode & Cleanup** | Nov 2026 – Dec 2026 | Live Dark K3s, `kubeztl`, ESO, **KubeOpenCode**, **Kyverno + Policy Reporter**, `ResourceSet`, Cosign | Production Dark K3s behind OpenZiti, `ResourceSet` tenant isolation, `xNok/kubeopencode` fork, Winter Cleanup & 2027 PARA reset. |
| **6. The 2027 Direction** | 2027 Horizon | **Ansible** + **Flux Operator (`ResourceSet` / `ExternalArtifact`)** + **SLSA/OCI** + **`tofu-controller`** + **Headlamp Plugin & Skills** | A small, DevSecOps-first, **Portainer-inspired** platform with 4 bounded projects & stop conditions. |

---

## Era 1: Foundations — Docker, Caddy, Portainer & DevOps 101 (Jan 2021 – Dec 2023)

`infra-bootstrap-tools` began on **January 16, 2021** with a simple mission: automate Docker, **Caddy** (with Let's Encrypt), and **Portainer** on a small self-hosted server.

Through **2022 and 2023**, that personal setup doubled as the code companion for my DevOps 101 writing:
- Provisioning DigitalOcean droplets and AWS instances with **Terraform**, and generating Ansible inventories directly from Terraform state.
- Splitting Docker Swarm manager and worker roles cleanly, adding a dedicated `portainer` Ansible role, and publishing a custom Caddy image to GHCR.

What made **Portainer + Docker Swarm** click for so long was simple: single-binary simplicity paired with an intuitive UI over declarative stack files.

---

## Era 2: Classic Swarm Hardening — Caddy Auth, Stacks v1, n8n, OpenZiti & Galaxy (Feb 2024 – Jun 2025)

From early **2024 through mid-2025**, the Swarm stack grew up:
- **2024:** Portainer moved behind Caddy ACL/OAuth policies (`2024-02`), **Stacks v1** introduced structured Compose stack definitions (`2024-07`), Caddy gained automated DigitalOcean DNS, and we added PR deployment locks and early Cosign image signing.
- **Early 2025:** We experimented with our first **OpenZiti** Swarm stack (`2025-02`), added the Rclone volume plugin, wired up **n8n** as the long-running personal automation backbone (`2025-03`), upgraded the baseline to Ubuntu 24.04, launched the **Hugo documentation site**, and published the **`xnok.infra_bootstrap_tools` Ansible Collection** to Ansible Galaxy (`2025-06`).

Even today, **Docker Swarm remains a supported Day-0 option** inside `xnok.infra_bootstrap_tools` for low-spec hardware and pragmatic homelabs.

---

## Era 3: Polyglot Releases & The Agentic Wave — Changesets, Prefect & Pydantic AI (Oct 2025 – Nov 2025)

Autumn **2025** was a dense burst of two things at once: **monorepo release engineering** and **AI agent experiments**.

- **Polyglot Releases:** We adopted **Changesets** across Ansible, Python, Stacks, and Terraform modules (`2025-10`–`2025-11`), built dynamic completion for the `ibt` bash wrapper, and launched the Hugo blog on GitHub Pages (`2025-11`).
- **The Agentic Wave:** Starting with MCP server templates for Portainer (`2025-10`), I built `agentic/` — pairing **Pydantic AI** with **Prefect** orchestration and **MCP Hub** (`2025-11`) to assign GitHub issues to Google's Jules agent — alongside Keycloak and SPIRE Swarm stacks.

Looking back honestly, three experiments from this stretch hit clear limits:
1. **`ibt` added friction instead of removing it.** Nobody wants to clone a repo and `source` a bash dispatcher just to wrap `docker compose` or `ansible-playbook`.
2. **Compose `stacks/` worked great on Swarm, not everywhere.** Stretching Compose files into a cross-platform local-to-prod abstraction wasn't strong enough compared to dedicated Kubernetes tooling.
3. **Standalone Python agent orchestration was heavy to maintain.** Maintaining custom Prefect + Pydantic AI glue for coding agents stopped making sense once Kubernetes-native agent runtimes arrived.

---

## Era 4: Hermetic Tooling & The Dark K3s / Flux D2 Shift (Jan 2026 – Oct 2026)

In **January 2026**, the repository pivoted hard toward reproducibility and Kubernetes:
- **Nix Flakes & PARA (`2026-01`):** Replaced ad-hoc setup scripts with task-focused Nix shells (`.#ansible`, `.#flux`, `.#docs`) and introduced the `docs/` PARA knowledge workflow.
- **K3s & Dark OpenZiti (`2026-01`–`2026-02`):** Shipped `k3s_os_hardening`, `k3s_server` (API bound strictly to `127.0.0.1`), and `k3s_flux_bootstrap` in Ansible — because Kubernetes operators unlock automated mTLS, admission control, and secret sync that pure Swarm cannot match cleanly.

![Architectural Parity: Docker Swarm vs Dark K3s](/images/diagrams/architectural-parity-swarm-k3s.png)

- **Flux D2 OCI & Kind CI (`2026-04`–`2026-06`):** Adopted ControlPlane's branchless **Flux D2 OCI** layout, splitting `kubernetes/fleet/` (cluster state) from `kubernetes/infra-addons/` (EKS-style curated Kustomize `Component`s on GHCR). Added OpenZiti External JWT Signer support (**Keycloak** verified and tested in Kind as a supported provider, with pluggable OIDC support such as Auth0 still in progress) and extracted inline workflow scripts into `bin/ci/` tested with **Bats**.
- **Conftest / OPA Everywhere (`2026-08`–`2026-10`):** Migrated CI workflows onto Nix shells, pinned third-party GitHub Actions to full commit SHAs, evaluated Flox (staying on Nix Flakes), and enforced CI/addon guardrails with **Conftest OPA** policies (`policies/ci/` and `allowed_addon_resources.rego`).

---

## Era 5: Production Dark K3s, KubeOpenCode, Kyverno & Winter Cleanup (Nov 2026 – Dec 2026)

Everything converged on a live cluster in **November–December 2026**:
- **Live Dark K3s (`2026-11`):** Dynamic OpenZiti ingress (`k3s.ziti`, `flux.ziti`), `kubeztl` packaged in Nix, and External Secrets Operator (1Password SDK) + ExternalDNS v0.20.0 running live.

![Dark K3s Zero-Trust Network Topology](/images/diagrams/dark-k3s-zero-trust-topology.png)

- **KubeOpenCode & Kyverno (`2026-11`):** Deployed **KubeOpenCode** (later upgraded to our `xNok/kubeopencode` 0.2.0 fork with `rtk`), added **Kyverno** + Kyverno Policies, built a **Flux `ResourceSet` tenant factory** with ServiceAccount impersonation, GitHub App tokens, and PSS `baseline`, and decommissioned the earlier `palette-agent` prototype.
- **Winter Cleanup & PARA Distillation (`2026-12`):** Added **Kyverno Policy Reporter UI** on `kyverno.ziti`, automated domain release pages + **Cosign** release signing, refreshed the root README around Deliverables, and distilled our 2025–2026 project notes into `docs/3-resources/`.
- **Closing Out December 2026:** The rest of this month stays focused on finishing cleanup, taking over maintenance of the **`xNok/kubeopencode` fork**, and running the **`cncf-landscape-a-to-z` content pipeline and newsletter** on KubeOpenCode (fully replacing Jules) before kicking off the 2027 projects next year.

---

## Era 6: Looking Ahead to 2027 — A Small, DevSecOps-First, Portainer-Inspired Platform on Flux

Going into **2027**, I don't want a sprawling lab repo or a custom PaaS monolith. Instead, I want `infra-bootstrap-tools` to become **a small, declarative, DevSecOps-first platform** that brings back what made **Portainer** great — a clear UI, a curated catalog, and low-friction deployments — while staying 100% native to **Ansible (Day-0)**, **Flux Operator & CNCF controllers (Day-1/2)**, and **Zero-Trust**.

### Design Inspirations Guiding 2027

- **HashiCorp:** Small, sharp, composable tools with clear contracts rather than a monolith.
- **Knative:** Simple developer ergonomics layered over **swappable backends** (pluggable perimeter: OpenZiti vs. public ingress; pluggable identity: Keycloak vs. Auth0).
- **Microsoft Radius & `tofu-controller`:** Declarative *Recipes* separating what an app needs from how external cloud/DNS/OIDC resources are provisioned.
- **Portainer & KubeOpenCode:** 100% declarative GitOps state underneath, intuitive operational UIs on top.
- **OCI + SLSA Everywhere:** End-to-end cryptographic provenance verified automatically before anything runs.

---

## What I Anticipate Exploring in 2027 (and How Far I'll Go)

To keep this project lean and operating on a **\$0/month baseline** (Kind + GitHub Actions + GHCR + Ansible Galaxy + GitHub Pages), every 2027 initiative is a **bounded project** with an explicit **stop condition** — feeding CI-verified code and practitioner writeups back into this site and [`cncf-landscape-a-to-z.com`](https://cncf-landscape-a-to-z.com/):

### 1. Verified Everything: OCI + SLSA + Admission Enforcement
- **What I'll explore:** Generating **SLSA v1.0** provenance (`actions/attest-build-provenance` and `cosign attest`) across our GHCR OCI artifacts and container images, then enforcing verification via **Flux `OCIRepository.spec.verify`** and **Kyverno** (including safely tracking floating tags like `:latest` by mutating verified images to immutable `@sha256:...` digests).
- **How far I'll go:** Enforce checks on our GHCR OCI artifacts and core workloads (`kubeopencode`, `openziti`) in `make k3s-test` and Dark K3s. **Stop before** operating self-hosted Rekor/Fulcio/Sigstore infrastructure.

### 2. A Flux-Native Marketplace (`ResourceSet` + `ResourceSetInputProvider`)
- **What I'll explore:** Turning `kubernetes/infra-addons/` into a GitOps marketplace using **`ResourceSet`** and **`ResourceSetInputProvider`** (`OCIArtifactTag` discovery + concise user inputs), adding `metadata.yaml` and input schemas so a 5-line declaration stamps out a verified `OCIRepository`, PSS-hardened `Namespace`, scoped RBAC, `ExternalSecret`, and OpenZiti service.
- **How far I'll go:** Prove the pattern end-to-end on Kind across 3–5 core addons/apps (`cert-manager`, `kyverno`, `openziti`, `kubeopencode`). **Stop before** building a custom marketplace backend API or database.

### 3. Declarative External Infra & Config Glue (`tofu-controller` + `ExternalArtifact`)
- **What I'll explore:** Adding **`tofu-controller`** to `infra-addons/` and prototyping **Flux `ExternalArtifact`** as the glue bridging OpenTofu outputs and pre-hydrated configurations into downstream `Kustomization`s — while evaluating **Microsoft Radius Recipes** vs. **Flux `ResourceSet` + `tofu-controller`**.
- **How far I'll go:** One working Kind/mock-provider Recipe POC and a clear architectural decision record. **Stop before** adopting a heavy multi-cloud control plane if Flux primitives already cover the gap.

### 4. Zero-Trust Operational UI & Modern DevXP (Headlamp Plugin + Boilerplate + Agent Skills)
- **What I'll explore:** Unifying the Portainer-style dark UI and agent integration behind OpenZiti — starting by adding **Headlamp** to the cluster and experimenting with a **KubeOpenCode Headlamp plugin** alongside Flux and Kyverno Policy Reporter views. On the developer side, expanding **Gruntwork Boilerplate** remote templates (`.boilerplates/infra-addon`, `.boilerplates/k3s-fleet`) and shipping **Agent Skills (`SKILL.md`)** so humans and agents share deterministic workflows — formally retiring `ibt`.
- **How far I'll go:** Experimenting via a Headlamp plugin plus thin, composable templates and Agent Skills wrapping native tools (`ansible-galaxy`, `flux`, `boilerplate`, `conftest`). **Stop before** writing a custom monolithic CLI or maintaining a full custom Kubernetes dashboard from scratch unless Headlamp hits hard UX limits.

---

## Wrapping Up

From the first Caddy + Portainer commits in early 2021 through the 2025 agentic experiments to a Dark K3s cluster in late 2026, `infra-bootstrap-tools` has always worked best when it stays grounded in real, tested infrastructure.

- Day-0 Swarm & K3s roles: `ansible-galaxy collection install xnok.infra_bootstrap_tools`
- Git-grounded timeline resource: [`docs/3-resources/project-timeline.md`](https://github.com/xNok/infra-bootstrap-tools/blob/main/docs/3-resources/project-timeline.md)
- 2027 roadmap & projects: [`docs/1-projects/2027-flux-devsecops-platform.md`](https://github.com/xNok/infra-bootstrap-tools/blob/main/docs/1-projects/2027-flux-devsecops-platform.md)
