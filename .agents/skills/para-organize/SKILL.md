---
name: para-organize
description: >-
  Classify, route, and validate notes across docs/1-projects, docs/2-areas,
  docs/3-resources, and docs/4-archives using Tiago Forte's PARA method adapted
  for infra-bootstrap-tools. Use whenever deciding where documentation belongs
  or auditing PARA structure and cross-references.
---

# PARA Organize (O — Organize)

Organize by **actionability**, not by topic — faithful to Tiago Forte's PARA method, adapted to a Docs-as-Code engineering monorepo.

## When to Use

- Unsure whether a note belongs in **Project**, **Subproject**, **Area**, **Resource**, or **Archive**.
- Routing new knowledge discovered during a task or PR.
- Auditing `docs/` for stale frontmatter, orphan files, or missing index links.

## PARA Decision Matrix

Ask these questions **in order** (stop at the first `Yes`):

| # | Question | Destination | Rule |
| :-: | :--- | :--- | :--- |
| 1 | Is this tied to a **finite goal** with a stop condition or exit criteria? | `docs/1-projects/<name>.md` | One root file per project. Finite scope. |
| 2 | Is it a smaller exploration or asset belonging to an **existing active project**? | `docs/1-projects/<parent>/<subproject>.md` | Subprojects are encouraged; keep them nested under `<parent>/`. |
| 3 | Is this an **ongoing standard or responsibility** maintained indefinitely (no end date)? | `docs/2-areas/<area>.md` | Currently: `infra-orchestration`, `security-identity`, `developer-experience`, `ai-workflow-automation`. |
| 4 | Is this **reusable reference knowledge** about a tool, architecture, or history useful across *multiple* projects/areas? | `docs/3-resources/<topic>.md` | Distilled patterns, gotchas, runbooks, decisions, and `project-timeline.md`. |
| 5 | Is this **completed, inactive, or superseded** work? | `docs/4-archives/projects/` | **STOP:** Run `para-distill` *before* moving anything here. |

## Non-Negotiable Rules

1. **Area Convergence Rule:** Once an Area exists in `docs/2-areas/`, every Project **must** declare at least one `related_areas` entry and converge its enduring outcomes back into that Area.
2. **Don't Duplicate Published Docs:** `docs/` is the staging workspace (raw & refined knowledge). Permanent public docs belong in `website/content/en/docs/` via `para-express`.
3. **Never Bypass Distillation:** Never archive a project straight out of `docs/1-projects/` without extracting its durable lessons into `docs/3-resources/` and `docs/2-areas/` first (`para-distill`).
4. **No Parallel Staging Folders:** Do not create extra staging trees (e.g., `_staging_para/`). Everything lives directly inside `1-projects`, `2-areas`, `3-resources`, or `4-archives`.

## Verification Checklist

1. Ensure frontmatter `related_projects`, `related_areas`, and `related_resources` use existing bare basenames (no `.md`).
2. Keep the index in `docs/README.md` synchronized with active/proposed projects, areas, and resources.
3. Run `./docs/validate-links.sh` and confirm it exits `0` (`✅ All cross-references are valid!`).
