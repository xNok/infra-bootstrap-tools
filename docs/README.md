# Staging PARA Workflow

This directory serves as the **Staging Area** for our "Docs as Code" workflow, organized using a hybrid PARA (Projects, Areas, Resources, Archives) method.

## Workflow Overview (PARA + CODE)

We separate "Work in Progress" (Staging in `docs/`) from "Published Docs" (`website/`). Every task flows through Tiago Forte's **CODE** lifecycle, supported by cross-agent skills under `.agents/skills/` (symlinked at `.claude/skills/`):

### 1. Capture (`.agents/skills/para-capture/SKILL.md`)
During a Pull Request (PR) or active exploration:
- Read relevant `2-areas/` and `3-resources/` first.
- Capture a living note in `1-projects/<current-task>.md` (one root markdown file per project; subprojects and supporting assets live inside `1-projects/<current-task>/`).
- Include goal, `related_areas`, hypotheses/trade-offs, stop condition, and verification gate.

### 2. Organize (`.agents/skills/para-organize/SKILL.md`)
Route notes by **actionability**, not by topic:
- **Area Convergence Rule:** Once an Area exists, every Project must declare `related_areas` and converge its lasting decisions back into those Areas.
- Keep this index in sync and verify with `./docs/validate-links.sh`.

### 3. Distill (`.agents/skills/para-distill/SKILL.md`) — *Mandatory Before Archiving*
Once a project is completed or superseded:
- **Distill first, archive second:** Extract enduring lessons, gotchas, architectural decisions, and tool workflows into the relevant `3-resources/` and `2-areas/` notes so operational knowledge compounds rather than disappearing into archives.
- Move the original project notes with `git mv` from `1-projects/` to `4-archives/projects/`.
- Update cross-references and verify with `./docs/validate-links.sh`.

### 4. Express (`.agents/skills/para-express/SKILL.md`)
Periodically, or when distilled knowledge is verified:
- Publish refined docs to `website/content/en/docs/`, retrospectives/case studies to `website/content/en/blog/`, or `cncf-landscape-a-to-z` content strictly grounded in distilled notes, live code, and git history (`3-resources/project-timeline.md`).

## Folder Structure

- **1-projects/**: Active and proposed initiatives with a clear scope and stop condition.
- **2-areas/**: Ongoing areas of responsibility.
- **3-resources/**: Core platform tools and reference material.
- **4-archives/**: Completed projects (`4-archives/projects/`) and historical article companions (`4-archives/articles/`).

---

## PARA System Index (2027 Reset)

### 📁 Projects (`1-projects/`)

**Active:**
- [2027-flux-devsecops-platform.md](./1-projects/2027-flux-devsecops-platform.md) — 2027 positioning & architecture exploration projects (SLSA/OCI, `ResourceSet` Marketplace, `tofu-controller` + `ExternalArtifact`, Headlamp plugin UI & DevXP)
- [cncf-landscape-a-to-z.md](./1-projects/cncf-landscape-a-to-z.md) — Content factory & CNCF Landscape A-to-Z visibility flywheel
- [para-code-agent-skills.md](./1-projects/para-code-agent-skills.md) — Cross-agent PARA + CODE skills (`.agents/skills/para-*`) and updated agent instructions

**Proposed (Feeding 2027 Projects):**
- [declarative-openziti-services.md](./1-projects/declarative-openziti-services.md) — GitOps-managed OpenZiti zero-trust overlay entities
- [evaluate-openziti-operator.md](./1-projects/evaluate-openziti-operator.md) — Evaluation of `alialjaffer/openziti-operator` for declarative OpenZiti management
- [floating-tags-slsa-validation.md](./1-projects/floating-tags-slsa-validation.md) — Kyverno SHA digest + Cosign/SLSA validation for floating tags
- [slsa-release-attestation-plan.md](./1-projects/slsa-release-attestation-plan.md) — SLSA v1.0 provenance attestations & machine-readable release tracking

### 🎯 Areas (`2-areas/`)

- [infra-orchestration.md](./2-areas/infra-orchestration.md) — Dual-track orchestration (Dark K3s + Flux OCI flagship & Docker Swarm pragmatic track)
- [security-identity.md](./2-areas/security-identity.md) — Zero-Trust (OpenZiti), Kyverno/Conftest policies, ESO, and Cosign/SLSA supply chain
- [developer-experience.md](./2-areas/developer-experience.md) — Nix Flakes, Gruntwork Boilerplate, Kind CI, Changesets, and Agent Skills
- [ai-workflow-automation.md](./2-areas/ai-workflow-automation.md) — KubeOpenCode Kubernetes-native agent runtime & agentic DevXP

### 📚 Resources (`3-resources/`)

- [boilerplate.md](./3-resources/boilerplate.md) — Gruntwork Boilerplate remote scaffolding templates
- [caddy.md](./3-resources/caddy.md) — Reverse proxy & automated TLS (Swarm track)
- [changesets.md](./3-resources/changesets.md) — Hierarchical monorepo release management & multi-domain publishing
- [external-secrets-operator.md](./3-resources/external-secrets-operator.md) — 1Password SDK & GitHub token secrets sync
- [flux.md](./3-resources/flux.md) — Flux Operator, Flux D2 OCI GitOps, `ResourceSet`, and `ExternalArtifact`
- [github-actions-ci.md](./3-resources/github-actions-ci.md) — Runner optimization, Conftest/OPA policies, PR lock hardening & Bats CI
- [k3s.md](./3-resources/k3s.md) — Dark K3s control plane, Ansible Day-0 bootstrap, DNS/LB & Kind parity
- [kubeopencode.md](./3-resources/kubeopencode.md) — Kubernetes-native AI coding agent runtime, multi-tenant isolation & dark UI
- [kyverno.md](./3-resources/kyverno.md) — Cluster admission policies, CEL `ValidatingPolicy`, SLSA verification & Policy Reporter
- [nix.md](./3-resources/nix.md) — Hermetic Nix Flakes devShells, CI usage & Flox evaluation
- [openziti.md](./3-resources/openziti.md) — Zero-trust overlay mesh, Auth0/Keycloak OIDC, `kubeztl` & dark Kubernetes access
- [portainer.md](./3-resources/portainer.md) — Container management UI (Swarm track & UX benchmark)
- [project-timeline.md](./3-resources/project-timeline.md) — Git-grounded 2021–2027 chronological timeline of the repository

### 📦 Archives (`4-archives/`)

- **Completed & Superseded Projects (`4-archives/projects/`):** 2025–2026 initiatives (Swarm env, Dark K3s initial bootstrap, Flux D2, KubeOpenCode install/upgrade, Kyverno addons, CI optimizations, Winter Cleanup, Nix refactor, legacy `agentic`/`n8n` prototypes)
- **Historical Article Companions (`4-archives/articles/`):** Vagrant, Docker Swarm, Terraform Cloud, Caddy, Ansible PR helper, and secret rotation demos

### Policy & Meta References

- **[ANALYSIS_SUMMARY.md](./ANALYSIS_SUMMARY.md)** — Initial PARA baseline scan (Jan 2025)
- **[policies/ci.md](./policies/ci.md)** & **[policies/kubernetes.md](./policies/kubernetes.md)** — Conftest/OPA policy documentation
- **[SECRETS.md](./SECRETS.md)** — Repository secrets overview

---

**PARA System Established**: January 25, 2025  
**2027 Reset**: December 6, 2026 (`2027-flux-devsecops-platform`)  
**Validation**: Run `./docs/validate-links.sh` to verify all cross-references.
