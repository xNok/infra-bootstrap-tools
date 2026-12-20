# Agent Guidelines for `infra-bootstrap-tools`

This repository follows a **Docs-as-Code** workflow built on Tiago Forte's **PARA** (where knowledge lives) and **CODE** (how work turns into knowledge and published content). Use the cross-agent skills under `.agents/skills/` (symlinked at `.claude/skills/`) on demand.

## 1. The PARA Decision Rules

Organize by **actionability**, not by topic:

- **Projects (`docs/1-projects/`)**: Finite goals with a stop condition or exit criteria. Exactly one root markdown file per project (`<project>.md`). Exploration and **subprojects** are encouraged under `docs/1-projects/<project>/<subproject>.md`.
- **Areas (`docs/2-areas/`)**: Ongoing responsibilities and standards with no end date (`infra-orchestration`, `security-identity`, `developer-experience`, `ai-workflow-automation`).
- **Resources (`docs/3-resources/`)**: Reusable tool/architecture reference knowledge, gotchas, runbooks, and git-grounded history (`project-timeline.md`) useful across multiple projects/areas.
- **Archives (`docs/4-archives/projects/`)**: Completed or superseded work — **never archive without distilling first**.

**Area Convergence Rule:** Once an Area exists, every Project must declare `related_areas` in its YAML frontmatter and converge its enduring lessons, invariants, and standards back into those Areas.

## 2. The CODE Workflow & Cross-Agent Skills

Activate the matching skill before executing each phase:

1. **C — Capture (`.agents/skills/para-capture/SKILL.md`)**: Before editing code or exploring, read relevant `2-areas/` and `3-resources/`, then capture a living note in `docs/1-projects/<project>.md` (goal, hypotheses, `related_areas`, stop condition, verification gate).
2. **O — Organize (`.agents/skills/para-organize/SKILL.md`)**: Route notes by actionability using the PARA decision matrix, enforce Area convergence, keep `docs/README.md` current, and validate links.
3. **D — Distill (`.agents/skills/para-distill/SKILL.md`)**: Mandatory **Distill-before-Archive** gate — extract durable patterns/gotchas into `docs/3-resources/` and update parent `docs/2-areas/` before `git mv` to `docs/4-archives/projects/`.
4. **E — Express (`.agents/skills/para-express/SKILL.md`)**: Publish grounded docs (`website/content/en/docs/`), blog posts (`website/content/en/blog/`), and `cncf-landscape-a-to-z` content strictly from distilled notes, live code, and git history.

## 3. Core Rules & Verification Commands

- **No Hidden Knowledge:** Never rely on internal chat memory. Capture discoveries in `docs/`.
- **Validate PARA links:** `./docs/validate-links.sh` (must exit `0`).
- **Hermetic dev environments:** `nix develop .#ansible`, `nix develop .#flux`, `nix develop .#docs`.
- **Policy & CI gates:** Conftest OPA policies live in `policies/`; CI scripts live in `bin/ci/` with Bats tests in `bin/tests/`; local Kind Flux D2 test runs via `make k3s-test`.
- **Releases:** Run `npx changeset add` when changing published deliverables (`RELEASE.md`).
