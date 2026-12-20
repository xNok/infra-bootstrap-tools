# Copilot Instructions for `infra-bootstrap-tools`

Keep changes grounded in the repository's actual layout, Nix toolchains, OPA policies, and **PARA + CODE** Docs-as-Code workflow. See [`AGENTS.md`](../AGENTS.md) for the authoritative rulebook.

## 1. Core Workflow — PARA + CODE Skills

All AI assistants (Copilot, Antigravity, KubeOpenCode/OpenCode, Codex, Claude Code) follow the 4 skills under `.agents/skills/` (symlinked at `.claude/skills/`):

1. **Capture** (`.agents/skills/para-capture/SKILL.md`): Read relevant `docs/2-areas/` and `docs/3-resources/` first, then capture a living project note in `docs/1-projects/<project>.md` (subprojects encouraged under `docs/1-projects/<project>/`).
2. **Organize** (`.agents/skills/para-organize/SKILL.md`): Classify by actionability (Project vs. Subproject vs. Area vs. Resource vs. Archive) and enforce the **Area Convergence Rule**.
3. **Distill** (`.agents/skills/para-distill/SKILL.md`): Mandatory **Distill-before-Archive** — extract durable lessons into `docs/3-resources/` and update `docs/2-areas/` before moving projects to `docs/4-archives/projects/`.
4. **Express** (`.agents/skills/para-express/SKILL.md`): Publish grounded docs/blog posts to `website/` and `cncf-landscape-a-to-z` from distilled notes and verified git history (`docs/3-resources/project-timeline.md`).

Always run `./docs/validate-links.sh` after editing `docs/`.

## 2. Repository Layout (2026/2027)

- **`ansible/`** — Published Ansible Galaxy collection (`xnok.infra_bootstrap_tools`) for Day-0 host & cluster bootstrap (pragmatic Docker Swarm track + security-first Dark K3s track: `k3s_os_hardening` → `k3s_server` → `k3s_flux_bootstrap`).
- **`kubernetes/infra-addons/`** — Curated EKS-style Flux D2 OCI catalog of controllers (`cert-manager`, `trust-manager`, `kyverno`, `openziti`, `external-secrets`, `external-dns`), guarded by OPA policy (`policies/kubernetes/allowed_addon_resources.rego`).
- **`kubernetes/fleet/`** — Cluster-specific Flux configurations (`kind`, `k3s`) layered strictly via `valuesFrom` ConfigMaps (never `spec.values` or leaky JSON6902 patches).
- **`kubernetes/apps/` & `.kubeopencode/`** — Application workloads and **KubeOpenCode** (`xNok/kubeopencode` fork) multi-tenant agent runtimes isolated via Flux `ResourceSet` + SA impersonation + Kyverno CEL `ValidatingPolicy`.
- **`terraform/`** — Cloud VM/networking modules (DigitalOcean, AWS).
- **`stacks/`** — Docker Swarm Compose stacks (Caddy, Portainer, Rclone).
- **`policies/`** — Conftest/OPA Rego policies for GitHub Actions (`policies/ci/`) and `infra-addons` boundaries (`policies/kubernetes/`).
- **`bin/ci/` & `bin/tests/`** — Extracted CI shell scripts (no multiline inline YAML scripts) with Bats unit tests and Kind Flux D2 integration tests.
- **`website/`** — Hugo docs & blog site deployed to GitHub Pages.
- **`docs/`** — PARA + CODE knowledge staging workspace (`1-projects/`, `2-areas/`, `3-resources/`, `4-archives/`).

## 3. Standard Toolchains & Verification

- **Use Nix Flakes (do not use legacy `ibt` bash wrappers):**
  - `nix develop .#ansible` — Ansible & Terraform work
  - `nix develop .#flux` — Kubernetes, Flux, Kind, Helm, `kubeztl`
  - `nix develop .#docs` — Hugo & Go website builds
- **Key checks:**
  - PARA cross-references: `./docs/validate-links.sh`
  - Local Kind Flux D2 test: `make k3s-test` (`bin/tests/flux-d2/test.sh`)
  - Pre-commit & Conftest OPA checks: `pre-commit run --all-files`
  - Ansible collection build/install: `make install-collection`
  - CI script tests: `./bin/ci/lib/run-bats-tests.sh`
- **Releases:** Managed via Changesets (`npx changeset add`; see `RELEASE.md`). All third-party GitHub Actions must be SHA-pinned with least-privilege permissions and explicit timeouts (`policies/ci/`).

## 4. Security & Secrets Hygiene

- Never commit secrets or plaintext credentials. Production K3s uses External Secrets Operator (1Password SDK) and short-lived GitHub App tokens.
- Keep `kubernetes/infra-addons/` free of workloads, `ExternalSecret`s, and cluster-specific hostnames.
