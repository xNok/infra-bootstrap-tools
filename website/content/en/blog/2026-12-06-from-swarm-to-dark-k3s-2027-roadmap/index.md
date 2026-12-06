---
title: "From Docker Swarm & n8n to Dark K3s: The Evolution of infra-bootstrap-tools and Our 2027 Roadmap"
date: 2026-12-06
author: xNok
draft: false
summary: "A timeline retrospective on infra-bootstrap-tools—from the classic Docker Swarm, Caddy, Portainer, and n8n stack, through Prefect/Pydantic AI agentic experiments, to Dark K3s with Flux OCI, OpenZiti, Kyverno, and KubeOpenCode—and what we plan to explore in 2027."
tags:
  - Retrospective
  - Kubernetes
  - FluxCD
  - Zero-Trust
  - DevSecOps
  - Ansible
  - Roadmap
---

# From Docker Swarm & n8n to Dark K3s: The Evolution of infra-bootstrap-tools and Our 2027 Roadmap

When I started [`infra-bootstrap-tools`](https://github.com/xNok/infra-bootstrap-tools), it wasn't trying to be a platform. It was a practical way to manage my own small self-hosted servers—a place to run experiments, keep **n8n** workflows humming on a cheap VPS, and learn DevOps patterns in the open.

Over the last couple of years, both the repository and the broader tech landscape shifted dramatically. Writing generic "how to use Tool X" articles stopped paying the bills, AI-assisted development changed how we interact with infrastructure, and running a sprawling personal lab started costing more time and cloud spend than it was worth.

At the same time, the actual engineering inside this repo matured into something much sharper. Looking back, the project has gone through three distinct eras—and we're now stepping into a fourth for **2027**.

---

## The Timeline at a Glance

| Era | Core Stack | Primary Goal | What Stayed vs. What Changed |
| :--- | :--- | :--- | :--- |
| **1. Classic Stack** | Terraform + Ansible + **Docker Swarm** + **Caddy** + **Portainer** + **n8n** | Pragmatic, low-cost self-hosting & learning DevOps | **Stayed:** Ansible Galaxy collection (`xnok.infra_bootstrap_tools`) & Swarm as a lightweight Day-0 option. |
| **2. Agentic & Workflow Experiments** | Compose `stacks/` + `ibt` CLI + **Prefect** + **Pydantic AI** + **MCP Hub** | Bridging local dev to prod & automating GitHub workflows with Python agents | **Stayed:** Nix Flakes, Changesets, Conftest OPA policies, Bats, 1Password hygiene.<br>**Retired/Superseded:** `ibt` bash wrapper, standalone `agentic/` prototypes, universal Compose abstractions. |
| **3. Dark K3s Migration (2026)** | Ansible K3s bootstrap + **Flux D2 OCI** + **OpenZiti** + **Kyverno** + **KubeOpenCode** | Zero-trust Kubernetes GitOps, curated addons, & \$0/mo Kind CI | **Core Shift:** K8s operators unlocked automated mTLS, admission policies, and dark overlay networking that Swarm couldn't match. |
| **4. 2027 Direction** | **Portainer-inspired DevSecOps Platform** on Flux (`ResourceSet`, `ExternalArtifact`, `tofu-controller`, SLSA) | Small, composable, zero-trust platform with a Flux-native marketplace & visual UI | **Focus:** 4 bounded exploration spikes feeding CI-verified code and practitioner writeups. |

---

## Era 1: The Classic Stack — Docker Swarm, Caddy, Portainer & n8n

For a very long time, my self-hosted baseline was wonderfully boring—and that was a feature.

- **Day-0 provisioning:** Terraform spun up small cloud VMs (DigitalOcean / AWS), and **Ansible** (published as `xnok.infra_bootstrap_tools` on Ansible Galaxy) installed Docker, initialized a Swarm cluster, and wired up Day-2 helpers like zero-downtime secret rotation and PR locking.
- **Ingress & UI:** **Caddy** handled reverse proxying and automatic Let's Encrypt TLS on ports 80/443, while **Portainer** gave me a clean web dashboard over the cluster.
- **Workloads:** **n8n** ran continuously as my personal automation backbone, alongside small custom apps and Rclone-backed volumes.

What I loved about **Portainer + Swarm** was the balance of declarative stack files with an immediate visual UI. You didn't need a full-time SRE team to see what was running, inspect logs, or deploy a stack.

That pragmatic spirit hasn't disappeared. **Docker Swarm is still a supported Day-0 track** in `xnok.infra_bootstrap_tools` for low-spec hardware or simple homelabs where a single-binary container orchestrator is genuinely the right tool.

---

## Era 2: The Agentic & Workflow Era — Prefect, Pydantic AI, MCP Hub & `ibt`

As AI tooling exploded, I wanted to go beyond visual `n8n` workflows and explore programmatic agent orchestration—while also trying to make this monorepo feel like a unified toolkit.

That led to a wave of experimentation:
- **`agentic/` (Prefect + Pydantic AI + MCP Hub):** A Python workflow setup connecting Pydantic AI agents to GitHub and Google's Jules API through an MCP Hub, orchestrated by Prefect.
- **Dual-mode `stacks/`:** Writing `.local.yaml` and `.yaml` Docker Compose definitions to run stacks like `n8n` and `prefect` both locally and on Swarm.
- **`ibt` (`bin/bash/ibt.sh`):** A sourced bash dispatcher wrapping setup scripts, stacks, and Dockerized tool aliases with tab completion.

Looking at it honestly, some of those experiments hit real walls:
1. **`ibt` added friction instead of removing it.** Nobody wants to clone a monorepo and `source` a bash wrapper just to run `docker compose` or `ansible-playbook`.
2. **Compose `stacks/` worked great on Swarm, not everywhere.** Trying to stretch Compose files to be a universal local-to-prod abstraction quickly runs out of steam compared to dedicated tooling.
3. **Standalone Python agent stacks were heavy to maintain.** Once **KubeOpenCode** entered the picture, maintaining custom Prefect + Pydantic AI glue for coding workflows stopped making sense.

Yet this era produced the **engineering guardrails** that still power the entire repo today:
- **Hermetic Nix Flakes** (`.#ansible`, `.#flux`, `.#docs`, `.#full`) replacing brittle setup scripts.
- **Conftest / OPA Policy-as-Code** (`policies/ci/` and `policies/kubernetes/`) enforcing pinned action SHAs, least-privilege CI permissions, timeouts, and addon boundaries.
- **Hierarchical Changesets + Cosign signing** for multi-domain releases, plus **Bats** tests for CI scripts.

---

## Era 3: The Migration to Kubernetes — Dark K3s, Flux OCI, OpenZiti & KubeOpenCode (2026)

The move to K3s wasn't about chasing Kubernetes hype—it happened because **security and Day-2 automation hit a ceiling in pure Swarm**.

Without Kubernetes operators and admission controllers, it's hard to get automated cluster-wide mTLS, cryptographic image verification, declarative secrets sync, and policy enforcement without building custom scripts around everything. Moving to K3s let off-the-shelf CNCF controllers carry that weight.

![Architectural Parity: Docker Swarm vs Dark K3s](/images/diagrams/architectural-parity-swarm-k3s.png)

### What Changed in the 2026 Architecture

1. **Ansible stayed the key Day-0 bootstrap piece:**
   Instead of abandoning Ansible, we focused it cleanly on the host-to-cluster handoff: `k3s_os_hardening` (default-deny UFW) → `k3s_server` (bound strictly to `127.0.0.1`) → `k3s_flux_bootstrap` (installing the **Flux Operator**).
2. **Going "Dark" with OpenZiti:**
   Port `6443` is never exposed to the public internet. Everything—the Kubernetes API (`k3s.ziti`), Flux UI (`flux.ziti`), Kyverno Policy Reporter, and **KubeOpenCode** (`opencode.ziti`)—is reachable exclusively across an **OpenZiti** zero-trust overlay mesh, backed by `cert-manager`, `trust-manager`, and External JWT Signers (Keycloak in local Kind, Auth0 in production).

   ![Dark K3s Zero-Trust Network Topology](/images/diagrams/dark-k3s-zero-trust-topology.png)

3. **`kubernetes/infra-addons/` as EKS-Style Managed Add-ons:**
   Rather than dumping everything into one monolithic cluster directory, `infra-addons/` is curated like **AWS EKS Managed Add-ons**—a catalog of Kustomize `Component`s (`cert-manager`, `trust-manager`, `kyverno`, `openziti`, `external-secrets`) packaged as **Cosign-signed OCI artifacts** on GHCR. An OPA rule (`allowed_addon_resources.rego`) strictly blocks workloads or secrets from leaking into the addon layer.
4. **KubeOpenCode & Tenant Security:**
   We deployed `xNok/kubeopencode` onto K3s with Pod Security Standards (`baseline`), scoped tenant RBAC, and External Secrets Operator syncing GitHub App and LLM credentials (`opencode-go`, Google GenAI) from 1Password—decommissioning the earlier `palette-agent` and `agentic/` prototypes.
5. **\$0/month Verification & Winter Cleanup:**
   Every Flux D2 + OpenZiti + Keycloak change is validated end-to-end on an ephemeral **Kind cluster + local OCI registry** (`make k3s-test`). We stripped out `node_modules/` bloat, refreshed the root README around real deliverables, and reset our `docs/` PARA workspace for 2027.

---

## Era 4: Looking Ahead to 2027 — A Small, DevSecOps-First Platform on Flux

That brings us to the **2027 direction**.

I still miss what **Portainer** got right: a clear visual UI, a curated catalog of things you can deploy in minutes, and minimal friction between "I want this running" and "it's live." **KubeOpenCode** hits that same sweet spot—100% declarative Kubernetes CRDs underneath, with a clean UI on top.

The thesis for 2027 is simple: **can we build a small, self-hosted, Portainer-inspired platform on top of Flux Operator and Kubernetes controllers—with Zero-Trust and DevSecOps baked in from day one, and \$0/month infrastructure overhead?**

### Design Inspirations Guiding 2027

- **HashiCorp Ecosystem:** Small, sharp, composable tools with clear contracts instead of a custom monolith.
- **Knative:** Simple developer experience over **swappable backends** (e.g., OpenZiti dark overlay vs. public Gateway/Caddy; Keycloak vs. Auth0).
- **Microsoft Radius + `tofu-controller`:** Declarative *Recipes* that separate what an app/platform needs from how external cloud/DNS/OIDC resources are provisioned.
- **Portainer & KubeOpenCode:** Declarative GitOps state underneath, intuitive operational UIs on top.
- **OCI + SLSA Everywhere:** Every addon, module, and workload cryptographically attested and verified automatically.

### What I Anticipate Exploring in 2027 (and How Far I'll Go)

To keep the project lean and fun—without turning it into an unmaintainable enterprise clone—I'm structuring 2027 around **four bounded exploration spikes**. Each spike has an explicit **stop condition** and feeds both a Kind CI proof and a technical case study (part of keeping our content factory alive around real, tested artifacts and [`cncf-landscape-a-to-z.com`](https://cncf-landscape-a-to-z.com/)):

#### 1. "Verified Everything": OCI + SLSA + Admission Enforcement
- **What I'll explore:** Generating **SLSA v1.0** build provenance (`actions/attest-build-provenance` / `cosign attest`) for our GHCR OCI artifacts and images, then enforcing verification at reconciliation and admission time using Flux `OCIRepository.spec.verify` and **Kyverno** (including resolving floating tags like `:latest` on agent workloads to verified `@sha256:...` digests).
- **How far I'll go:** Enforce verification on our own GHCR OCI bundles and core workloads (`kubeopencode`, `openziti`) in Kind CI. **Stop before** operating self-hosted Sigstore/Rekor/Fulcio infrastructure.

#### 2. A Flux-Native Marketplace (`ResourceSet` + `ResourceSetInputProvider`)
- **What I'll explore:** Turning `kubernetes/infra-addons/` into a true GitOps marketplace using Flux Operator's **`ResourceSet`** and **`ResourceSetInputProvider`** (`OCIArtifactTag` discovery + concise user inputs). Adding `metadata.yaml` and input schemas per addon so a 5-line selection stamps out a verified `OCIRepository`, PSS-hardened `Namespace`, RBAC, and OpenZiti exposure automatically.
- **How far I'll go:** Prove the marketplace flow end-to-end on Kind across 3–5 core addons/apps (`cert-manager`, `kyverno`, `openziti`, `kubeopencode`). **Stop before** building a custom marketplace backend API or database.

#### 3. Declarative External Infra & Config Glue (`tofu-controller` + `ExternalArtifact`)
- **What I'll explore:** Adding **`tofu-controller`** to `infra-addons/` and prototyping **Flux `ExternalArtifact`** as the glue layer bridging OpenTofu outputs (DNS, OIDC clients, cloud resources) and hydrated cluster configurations into downstream Flux `Kustomization`s. Alongside this, evaluating **Microsoft Radius Recipes** vs. pure **Flux `ResourceSet` + `tofu-controller`**.
- **How far I'll go:** One working Kind/mock-provider Recipe POC plus an architectural decision record picking the cleaner pattern. **Stop before** adopting a heavy multi-cloud control plane if Flux primitives already cover the gap.

#### 4. Zero-Trust Operational UI & Modern DevXP (Boilerplate + Agent Skills)
- **What I'll explore:** Unifying the Portainer-style dark UI plane behind OpenZiti (Flux Operator UI / Headlamp + Kyverno Policy Reporter + KubeOpenCode), expanding **Gruntwork Boilerplate** remote templates (`.boilerplates/`) with `infra-addon` and `k3s-fleet` generators, and packaging our workflows as **Agent Skills (`SKILL.md`)** while formally retiring `ibt`.
- **How far I'll go:** Thin, composable templates, UI links, and Agent Skills over standard tools (`ansible-galaxy`, `flux`, `boilerplate`, `conftest`). **Stop before** building a custom monolithic CLI or custom React dashboard.

---

## Wrapping Up

`infra-bootstrap-tools` has gone from one OVH box running `n8n` and Docker Swarm to a testing ground for **Zero-Trust Dark K3s, Flux OCI, OPA/Kyverno guardrails, and Kubernetes-native agents**—while keeping Ansible and Swarm right where they still shine.

If you're following along or want to borrow pieces for your own homelab or edge cluster:
- Explore the [Ansible Collection (`xnok.infra_bootstrap_tools`)](https://galaxy.ansible.com/ui/repo/published/xnok/infra_bootstrap_tools/) for Day-0 Swarm and K3s bootstrap.
- Check out [`kubernetes/infra-addons/`](https://github.com/xNok/infra-bootstrap-tools/tree/main/kubernetes/infra-addons) and run `make k3s-test` locally with Kind.
- Follow the 2027 roadmap notes in [`docs/1-projects/2027-flux-devsecops-platform.md`](https://github.com/xNok/infra-bootstrap-tools/blob/main/docs/1-projects/2027-flux-devsecops-platform.md) as each spike lands.
