---
name: para-capture
description: >-
  Start a new project, feature, investigation, or exploratory subproject using
  the repo's PARA + CODE Capture workflow. Use before writing code or diving
  into architectural exploration in infra-bootstrap-tools.
---

# PARA Capture (C — Capture)

Capture context, hypotheses, and intent in `docs/1-projects/` before changing code — using **living project notes**, not rigid greenfield waterfall specs.

## When to Use

- Starting a new feature, fix, research question, or roadmap item.
- Spinning up an exploratory subproject inside an active parent project.
- Discovering unexpected behavior or trade-offs that shouldn't stay hidden in chat memory.

## Workflow

1. **Read Context First (No Cold Starts):**
   - Check `docs/README.md` for active projects.
   - Read relevant `docs/2-areas/*.md` and `docs/3-resources/*.md` (and `policies/` if touching CI or `kubernetes/infra-addons/`).
2. **Choose Project vs. Subproject:**
   - **Root project:** `docs/1-projects/<project-name>.md` (exactly one markdown file at the root of `1-projects/` per project).
   - **Subproject / supporting notes:** `docs/1-projects/<parent-project>/<subproject>.md` (exploration and subprojects are explicitly encouraged).
3. **Add Valid PARA Frontmatter:**
   ```yaml
   ---
   type: project
   status: active # or proposed
   description: One-sentence summary of the finite goal.
   related_projects:
     - <existing-project-basename>
   related_areas:
     - <existing-area-basename> # required — Area Convergence Rule
   related_resources:
     - <existing-resource-basename>
   ---
   ```
   Use bare basenames without `.md` so `./docs/validate-links.sh` resolves them cleanly.
4. **Keep the Spec Lightweight & Exploratory:**
   Include these sections (keep them brief and update as you learn):
   - **Problem & Goal:** What finite outcome defines success?
   - **Hypotheses / Options & Trade-offs:** Capture what you are exploring and what you tried.
   - **Area Convergence:** Which `docs/2-areas/` responsibility does this project strengthen or update?
   - **Stop Condition & Non-Goals:** How far do we go before stopping or spinning off a follow-up project?
   - **Verification Gate:** Concrete repo checks (`./docs/validate-links.sh`, `make k3s-test`, `conftest`, `bats`, `pre-commit`).
5. **Validate Links:**
   - If you added a new root project file, register it in `docs/README.md`.
   - Run `./docs/validate-links.sh` when finished.
