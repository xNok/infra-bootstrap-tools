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

## Triggers & Handoffs

- **Use when:** Deciding where a new or existing note belongs, auditing `docs/` for structural drift, or fixing broken PARA cross-references.
- **Hand off to `para-distill`:** Whenever a project is finished, cancelled, or superseded (never archive directly).
- **Hand off to `para-express`:** Whenever content is ready for public docs/blogs in `website/`.

## Ordered Decision Tree (Stop at First Match)

1. **Finite goal with a stop condition or exit criteria?** → `docs/1-projects/<slug>.md`
2. **Exploratory branch, POC, or supporting asset of an existing active project?** → `docs/1-projects/<parent-slug>/<subproject-slug>.md`
3. **Ongoing standard, invariant, or responsibility maintained indefinitely (no end date)?** → `docs/2-areas/<area>.md`
4. **Reusable reference knowledge about a tool, pattern, or history useful across *multiple* projects/areas?** → `docs/3-resources/<topic>.md`
5. **Completed, inactive, or superseded project?** → **STOP:** run `para-distill` first, then `git mv` to `docs/4-archives/projects/`.

## Tricky Edge-Case Routing Table

| Situation | Where It Goes | Why |
| :--- | :--- | :--- |
| Evaluating a new tool (e.g., `openziti-operator`, `tofu-controller`, `flox`) | `docs/1-projects/evaluate-<tool>.md` while active → distill verdict into `docs/3-resources/<tool>.md` when done | An evaluation has a finite decision/stop condition; only the enduring verdict is a Resource. |
| Discovering a Flux/OpenZiti/Kyverno gotcha during an active project | Log in `docs/1-projects/<active>.md` immediately → distill into `docs/3-resources/{flux,openziti,kyverno}.md` | Preserves project context now and makes the lesson reusable across future projects. |
| Writing an ongoing repo invariant (e.g., "all `infra-addons` pass Conftest OPA") | `docs/2-areas/<area>.md` + enforce in `policies/` | No end date; applies continuously to all future work. |
| Considering creating a 5th Area | **Default: NO — ask the user first** | The 4 existing Areas (`infra-orchestration`, `security-identity`, `developer-experience`, `ai-workflow-automation`) intentionally cover the repo. |
| Writing a user-facing install guide, tutorial, or retrospective post | `website/content/en/{docs,blog}/` via `para-express` | `docs/` is internal staging; `website/` is the published artifact. |
| Tempted to create a new top-level staging folder (e.g., `_staging_para/`) | **Do NOT** | All staging lives strictly inside `1-projects`, `2-areas`, `3-resources`, or `4-archives`. |

## Area Convergence Rule

Once an Area exists in `docs/2-areas/`, **every** root file in `docs/1-projects/*.md` must:
1. Declare at least one valid entry in `related_areas:`.
2. Explicitly state inside its body how it contributes to or updates those Areas.
3. Feed its enduring standards/scope changes back into those Areas before archiving.

## Exact Audit Commands

```bash
# 1. Check 1-root-file rule & inspect subprojects
find docs/1-projects -maxdepth 2 -name '*.md' | sort

# 2. Check for stray top-level staging directories
ls -la docs/

# 3. Verify all frontmatter cross-references resolve (must exit 0)
./docs/validate-links.sh

# 4. Check frontmatter lists use exact 2-space `  - <basename>` (no .md suffix)
grep -rnE "^  - .*\.md$" docs/1-projects/*.md docs/2-areas/*.md || echo "clean"
```

## Anti-Patterns (Avoid)

- Filing by topic instead of actionability (e.g., putting active work straight into `3-resources/`).
- Leaving completed projects parked in `1-projects/` or moving them to `4-archives/` without distilling.
- Creating orphan folders under `1-projects/<name>/` without a matching root `1-projects/<name>.md`.
- Using `.md` suffixes or 4-space indentation inside `related_*` YAML lists (breaks `validate-links.sh`).

## Exit Checklist

- [ ] Every file sits in its exact PARA bucket per the Decision Tree & Edge-Case Table
- [ ] Every `docs/1-projects/*.md` declares ≥1 valid `related_areas` entry
- [ ] Zero stray staging folders under `docs/`
- [ ] `docs/README.md` matches the actual contents of `1-projects/`, `2-areas/`, and `3-resources/`
- [ ] `./docs/validate-links.sh` exited `0`
