---
type: project
status: active
description: Codify the PARA + CODE Docs-as-Code engineering workflow as 4 cross-agent skills (.agents/skills/para-*) and align AGENTS.md and Copilot instructions.
related_projects:
  - 2027-flux-devsecops-platform
  - cncf-landscape-a-to-z
related_areas:
  - developer-experience
  - ai-workflow-automation
related_resources:
  - kubeopencode
---

# Project: PARA + CODE Cross-Agent Skills

## 1. Problem & Goal

Rigid greenfield spec-driven development works poorly for an exploratory, brownfield infrastructure monorepo like `infra-bootstrap-tools`. Our **PARA** knowledge system (`docs/`) already fits this repo well, but AI agents struggle with two recurring mistakes:
1. **Misclassifying notes** across **Project**, **Subproject**, **Area**, **Resource**, and **Archive**.
2. **Jumping straight to archiving or generic writing** instead of running Tiago Forte's full **CODE** loop (**C**apture → **O**rganize → **D**istill → **E**xpress).

**Goal:** Package one focused, cross-agent skill per **CODE** phase under `.agents/skills/` (with a `.claude/skills` symlink) so Antigravity, KubeOpenCode/OpenCode, Codex, Copilot, and Claude Code follow the exact same workflow — while encouraging exploration and subprojects.

## 2. Design Principles

- **One skill per CODE phase (no heavy greenfield spec process):**
  - `para-capture` — Living project notes + subprojects with hypotheses, stop conditions, and verification gates.
  - `para-organize` — Actionability-based PARA decision matrix + Area Convergence Rule + `./docs/validate-links.sh`.
  - `para-distill` — Mandatory **Distill-before-Archive** extraction into `3-resources/` and `2-areas/`.
  - `para-express` — Grounded publishing into `website/` and `cncf-landscape-a-to-z` from distilled notes and real git history.
- **Why custom repo-native skills instead of generic PKM skills:** Research showed Tiago Forte / Forte Labs has not published official `SKILL.md` files, and community skills (e.g., `para-skill`, `para-second-brain`) target personal Obsidian vaults rather than a Docs-as-Code engineering monorepo with subprojects, Area convergence, CI checks, and a Hugo content pipeline.
- **Area Convergence Rule:** Once an Area exists in `docs/2-areas/`, every Project must declare `related_areas` and converge its lasting decisions, standards, and operational lessons back into those Areas.

## 3. Area Convergence

- **`developer-experience`:** Standardizes agent onboarding, `AGENTS.md`, `.github/copilot-instructions.md`, and progressive-disclosure skills.
- **`ai-workflow-automation`:** Gives KubeOpenCode and other coding agents deterministic, reusable knowledge-management procedures.

## 4. Stop Condition & Non-Goals

- **Done when:**
  - All 4 skills exist under `.agents/skills/para-{capture,organize,distill,express}/SKILL.md`.
  - `.claude/skills` symlink points to `../.agents/skills`.
  - `AGENTS.md`, `.github/copilot-instructions.md`, and `docs/README.md` are aligned to PARA + CODE and current 2026/2027 tooling.
  - `./docs/validate-links.sh` exits `0`.
- **Non-goals:** Adding a rigid waterfall spec-driven dev framework or installing external Obsidian/PKM-oriented tooling.

## 5. Verification Gate

- `./docs/validate-links.sh` passes with zero broken references.
- `.claude/skills/` resolves to `.agents/skills/`.
- All 4 `SKILL.md` files have valid YAML frontmatter (`name`, `description`).
- PR CI (`Pre-commit Checks`, Hugo `build`) passes cleanly.
