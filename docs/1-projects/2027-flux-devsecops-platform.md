---
type: project
status: active
description: 2027 positioning, architecture exploration, and roadmap for evolving infra-bootstrap-tools into a small, DevSecOps-first, Portainer-inspired platform built on Ansible, Flux Operator, OCI/SLSA, and Zero-Trust.
related_projects:
  - cncf-landscape-a-to-z
  - declarative-openziti-services
  - floating-tags-slsa-validation
  - slsa-release-attestation-plan
related_areas:
  - infra-orchestration
  - security-identity
  - developer-experience
  - ai-workflow-automation
related_resources:
  - k3s
  - flux
  - openziti
  - kyverno
  - portainer
  - kubeopencode
  - boilerplate
  - changesets
  - github-actions-ci
  - nix
  - project-timeline
---

# Project: 2027 Flux DevSecOps Platform & Bootstrap Architecture

## 1. Vision & Positioning (2027 Direction)

`infra-bootstrap-tools` evolves from a personal tutorial lab into a **small, declarative, DevSecOps-first self-hosted platform** — combining **Portainer-grade operational ergonomics** (visual UI, curated app/controller catalog, simple stack management) with a **zero-trust, supply-chain-verified Kubernetes GitOps core**.

### Core Pillars

- **Day-0 Host & Cluster Bootstrap (`ansible/` → Ansible Galaxy `xnok.infra_bootstrap_tools`):**
  Ansible remains the foundational bootstrap layer, turning blank VMs/bare-metal into hardened, cluster-ready hosts:
  - **Docker Swarm Track (Pragmatic Option):** Maintained as a low-overhead, single-binary option (`docker`, `docker_swarm_*`, Caddy, Portainer) for simple homelabs and low-spec hardware.
  - **Dark K3s Track (Security-First Flagship):** Hardened OS (`k3s_os_hardening`), private API bound to `127.0.0.1` (`k3s_server`), and Flux Operator handoff (`k3s_flux_bootstrap`). Kubernetes operators unlock zero-trust networking, admission security, and declarative external infra that pure Swarm cannot replicate cleanly.
- **Day-1 Managed Add-ons Catalog (`kubernetes/infra-addons/` → GHCR OCI):**
  Positioned as **EKS-style Managed Add-ons for self-hosted Kubernetes** — a curated, OPA-guarded (`policies/kubernetes/allowed_addon_resources.rego`), Cosign-signed, Kind-tested catalog of controllers (`cert-manager`, `trust-manager`, `kyverno`, `openziti`, `external-secrets`, `tofu-controller`, etc.).
- **Zero-Trust by Default:**
  No public Kubernetes API (`6443`) or admin ports. Human and workload connectivity traverses the **OpenZiti** overlay, backed by mTLS (`cert-manager` + `trust-manager`), external OIDC (`keycloak` / Auth0), **Kyverno** admission policies, and end-to-end **OCI + Cosign + SLSA** verification.

### Design Inspirations

| Inspiration | What We Borrow | How It Applies Here |
| :--- | :--- | :--- |
| **HashiCorp Ecosystem** | Small, sharp, composable tools with clear boundaries | Ansible (Day-0) + Flux (Day-1/2) + Boilerplate + OpenTofu — no custom monolith |
| **Knative** | Simple DevXP over swappable backends | Pluggable perimeter (`openziti` vs. public ingress) and identity (`keycloak` vs. Auth0) behind clean interfaces |
| **Microsoft Radius + `tofu-controller`** | Declarative *Recipes* separating app intent from infra provisioning | Flux `ResourceSet` + `tofu-controller` CRs provision external DNS/cloud/OIDC dependencies declaratively |
| **Portainer & KubeOpenCode** | 100% declarative underneath, intuitive visual UI on top | Flux Operator UI / Headlamp + Kyverno Policy Reporter + KubeOpenCode exposed privately over OpenZiti |
| **OCI + SLSA Everywhere** | Cryptographic provenance across every artifact | Cosign + SLSA attestations enforced by Flux `OCIRepository.spec.verify` and Kyverno |

### Operating Constraints

- **\$0/month baseline:** Ephemeral **Kind + GitHub Actions** for integration testing, **GHCR** for OCI artifacts, **Ansible Galaxy** for roles, and **GitHub Pages** (`website/`) for docs and release manifests.
- **Content Factory alignment:** Every completed project feeds practitioner-grade case studies into `website/` and [`cncf-landscape-a-to-z`](./cncf-landscape-a-to-z.md) backed by CI-verified code.

---

## 2. Target 4-Layer Architecture

```text
┌────────────────────────────────────────────────────────────────────────┐
│ 4. DevXP & Operational Plane (Portainer-Style UX + Agentic Tooling)    │
│    • Dark UIs over OpenZiti: Flux UI, Policy Reporter, KubeOpenCode    │
│    • Scaffolder & Skills: Gruntwork Boilerplate + Agent Skills (no ibt)│
├────────────────────────────────────────────────────────────────────────┤
│ 3. Flux-Native Marketplace & Config Glue                               │
│    • ResourceSetInputProvider (catalog discovery & user selections)    │
│    • ResourceSet (opinionated secure installer: PSS + RBAC + Ziti)     │
│    • ExternalArtifact + tofu-controller (Tofu ↔ K8s output bridge)     │
├────────────────────────────────────────────────────────────────────────┤
│ 2. Day-1 Managed Add-ons Catalog (kubernetes/infra-addons/ → GHCR OCI) │
│    • Curated Kustomize Components + metadata/schema + OPA guardrails   │
│    • Cosign-signed & SLSA-attested OCI bundles, verified in Kind CI    │
├────────────────────────────────────────────────────────────────────────┤
│ 1. Day-0 Host & Cluster Bootstrap (ansible/ → Ansible Galaxy)          │
│    • Dark K3s flagship (hardening + k3s + Flux Operator bootstrap)     │
│    • Docker Swarm pragmatic track (Docker + Swarm + Caddy + Portainer) │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 3. 2027 Projects (Scope, Stop Conditions & Content Output)

Each project is bounded to produce: **(1) a working Kind CI proof**, **(2) an ADR/doc update**, and **(3) a Content Factory case study**.

| Project | What We Explore | How Far We Go (Stop Condition / Non-Goals) | Kind CI Verification Gate | Content Factory Output |
| :--- | :--- | :--- | :--- | :--- |
| **1. Verified Everything (OCI + SLSA + Admission)** | SLSA v1.0 provenance (`actions/attest-build-provenance` / `cosign attest`) on `infra-addons` & images; Flux `OCIRepository.spec.verify` + Kyverno image/attestation policies (`floating-tags-slsa-validation`). | **Stop at:** Enforcing Cosign/SLSA verification on our GHCR OCI artifacts and core workloads (`kubeopencode`, `openziti`). **Non-goal:** Operating self-hosted Rekor/Fulcio/Sigstore infra. | `make k3s-test` rejects an unsigned/unattested OCI or container image while admitting signed ones. | *"End-to-End SLSA & Cosign Verification in Flux D2 + Kyverno on Kind"* |
| **2. Flux-Native Marketplace (`ResourceSet` + Metadata)** | Packaging `kubernetes/infra-addons/` as a browsable EKS-style catalog (`metadata.yaml` + input schema, `OCIArtifactTag` input provider, and a reusable `ResourceSet` installer stamping out `OCIRepository`, PSS `Namespace`, RBAC, and OpenZiti service). | **Stop at:** Proving the marketplace pattern across 3–5 core addons/apps (`cert-manager`, `kyverno`, `openziti`, `kubeopencode`). **Non-goal:** Building a custom marketplace backend API or database. | Kind test installs an addon purely via a 5-line `ResourceSetInputProvider` / `ResourceSet` entry. | *"Building a GitOps App Marketplace with Flux Operator ResourceSet & OCI"* |
| **3. Declarative External Infra & Glue (`tofu-controller` + `ExternalArtifact`)** | Adding `tofu-controller` to `infra-addons` and testing `ExternalArtifact` to bridge OpenTofu outputs / hydrated cluster configs into Flux `Kustomization`s; evaluating Microsoft Radius Recipes vs. Flux `ResourceSet` + `tofu-controller`. | **Stop at:** One working Kind/mock-provider Recipe POC + architectural ADR choosing the winning pattern. **Non-goal:** Adopting a heavy multi-cloud control plane if `ResourceSet` + `tofu-controller` covers it cleanly. | Kind test reconciles a Terraform/OpenTofu CR and propagates an output via `ExternalArtifact` / `ConfigMap` to a downstream workload. | *"Radius-Style Recipes on K3s: Bridging OpenTofu and Flux ExternalArtifact"* |
| **4. Operational UI & Modern DevXP (Headlamp Plugin + Boilerplate + Skills)** | Unified Zero-Trust UI + agent integration behind OpenZiti — starting by adding **Headlamp** to the cluster and experimenting with a **KubeOpenCode Headlamp plugin** (alongside Flux & Kyverno Policy Reporter views); expanding `.boilerplates/` (`infra-addon`, `k3s-fleet`); shipping Agent Skills (`SKILL.md`) and formally retiring `ibt`. | **Stop at:** Headlamp plugin experimentation plus thin composable templates and Agent Skills wrapping native tools (`ansible-galaxy`, `flux`, `boilerplate`, `conftest`). **Non-goal:** Writing a custom monolithic CLI or maintaining a full custom K8s dashboard from scratch unless Headlamp hits hard UX limits. | New `infra-addon` scaffolded from `.boilerplates/` passes `conftest` OPA policies and Kind smoke test out of the box. | *"From Portainer to Dark K3s: Zero-Trust Operational UIs & Agentic DevXP"* |

---

## 4. Roadmap & Immediate Priorities

### December 2026 (Current Focus)
1. **Repository & PARA Cleanup:** Finish pruning legacy drift and stabilizing the documentation/workspace baseline.
2. **`xNok/kubeopencode` Fork Takeover:** Maintain and stabilize our fork (`0.2.0` + OpenCode 2.x + `rtk`) running on Dark K3s.
3. **`cncf-landscape-a-to-z` Content Pipeline & Newsletter:** Run the content pipeline and newsletter on top of KubeOpenCode (replacing the earlier Jules integration).

### 2027 (Queued Projects)
1. **Start Project 1:** Wire SLSA provenance + Flux `OCIRepository.spec.verify` + Kyverno policy checks into `bin/tests/flux-d2/test.sh` (building on [`slsa-release-attestation-plan`](./slsa-release-attestation-plan.md) and [`floating-tags-slsa-validation`](./floating-tags-slsa-validation.md)).
2. **Follow with Project 2:** Define `kubernetes/infra-addons/SPEC.md` and prototype the `ResourceSet` marketplace installer on Kind.
