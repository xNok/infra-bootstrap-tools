---
name: para-capture
description: >-
  Start a new project, feature, investigation, or exploratory subproject using
  the repo's PARA + CODE Capture workflow. Use before writing code or diving
  into architectural exploration in infra-bootstrap-tools.
---

# PARA Capture (C — Capture)

Create or update a **living project note** in `docs/1-projects/` before editing code or exploring — capturing hypotheses, constraints, Area convergence, and stop conditions without rigid greenfield waterfall specs.

## Triggers & Non-Triggers

- **Use when:**
  - Starting a new feature, fix, evaluation, or roadmap item that changes behavior, architecture, or docs.
  - Spinning up an exploratory **subproject** inside an active parent project.
  - Discovering non-obvious behavior, gotchas, or trade-offs during implementation.
- **Do NOT use when:**
  - Fixing a 1-line typo or formatting error.
  - Closing or archiving a project (use `para-distill`).
  - Unsure where a note belongs (use `para-organize`).

## File & Naming Contract

- **Root project:** `docs/1-projects/<kebab-case-slug>.md` — **strictly ONE** markdown file per project at the root of `docs/1-projects/`.
- **Subproject / supporting docs:** `docs/1-projects/<parent-slug>/<subproject-slug>.md` — exploration and subprojects are explicitly encouraged; link back to `<parent-slug>` in frontmatter or header.
- **Terminology:** Always call initiatives **projects** (or **subprojects**), never "spikes". Use lowercase `kebab-case`.

## Exact Frontmatter Schema

`./docs/validate-links.sh` parses frontmatter lists with `awk` matching `^  - `. Follow this exact indentation and omit `.md` suffixes:

```yaml
---
type: project
status: active # allowed: active | proposed | evaluating | blocked
description: One-sentence summary of the finite goal and exit criteria.
related_projects:
  - <existing-project-basename>
related_areas:
  - <existing-area-basename> # MANDATORY (at least 1): Area Convergence Rule
related_resources:
  - <existing-resource-basename>
---
```

**Valid `related_areas` values** (check `docs/2-areas/` before editing):
- `infra-orchestration`
- `security-identity`
- `developer-experience`
- `ai-workflow-automation`

## Step-by-Step Procedure

1. **Read Context First (No Cold Starts):**
   - Read `docs/README.md` to confirm no duplicate active project exists.
   - Read the matching `docs/2-areas/<area>.md` and `docs/3-resources/<tool>.md` files (plus `policies/` when touching `.github/workflows/` or `kubernetes/infra-addons/`).
2. **Create or Update the Note** using the template below.
3. **Register New Root Projects:** Add one line to `docs/README.md` under **Projects (`1-projects/`)** (`Active`, `Proposed`, or `Evaluating`). Subprojects do not need separate root rows.
4. **Update as You Learn:** Record real findings, rejected options, and commands as dated bullets under **Living Log / Findings**.
5. **Validate:** Run `./docs/validate-links.sh` (must exit `0`).

## Living Project Template

```markdown
# Project: <Clear Title>

## 1. Context & Goal
<2–4 sentences: what problem exists in this repo and what finite outcome defines success.>

## 2. Hypotheses, Options & Trade-offs
| Option / Hypothesis | Pros | Cons / Risks | Status |
| :--- | :--- | :--- | :--- |
| Option A | ... | ... | Testing / Chosen / Rejected |

## 3. Area Convergence
- **`<area>`:** <What standard, invariant, or responsibility in `docs/2-areas/<area>.md` this project feeds back into.>

## 4. Stop Condition & Non-Goals
- **Done when:** <Concrete exit criteria.>
- **Non-goals:** <What this project explicitly will NOT do.>

## 5. Verification Gate
- [ ] `./docs/validate-links.sh` exits `0`
- [ ] <Exact repo check, e.g. `make k3s-test`, `pre-commit run --all-files`, `./bin/ci/lib/run-bats-tests.sh`, `npx changeset add`>

## 6. Living Log / Findings
- `YYYY-MM-DD`: <Fact observed, file path, commit SHA, or decision made.>
```

## Anti-Patterns (Avoid)

- **Cold-start planning:** Writing a plan without reading existing `2-areas/` and `3-resources/` first.
- **Waterfall specs:** Locking down rigid multi-page specs before testing assumptions on Kind/local tools.
- **Hidden chat memory:** Keeping discoveries, error messages, or rejected options only in conversation history.
- **Missing Area link:** Omitting `related_areas` or inventing a non-existent area name.

## Exit Checklist

- [ ] Path matches `docs/1-projects/<slug>.md` or `docs/1-projects/<parent>/<subproject>.md`
- [ ] Frontmatter uses exact 2-space `  - <basename>` syntax with ≥1 valid `related_areas` entry
- [ ] Stop condition, non-goals, and exact verification commands are filled in
- [ ] New root project is listed in `docs/README.md`
- [ ] `./docs/validate-links.sh` exited `0`
