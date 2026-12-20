---
name: para-distill
description: >-
  Extract enduring technical lessons, gotchas, architectural decisions, and
  runbooks from completed or superseded projects into docs/3-resources/ and
  docs/2-areas/ before archiving. Use when closing a project, finishing a major
  PR, or cleaning up docs/1-projects/.
---

# PARA Distill (D — Distill)

**Distill first, archive second.** Completed projects must permanently upgrade `docs/3-resources/` and `docs/2-areas/` before their raw notes move to `docs/4-archives/projects/`.

## Triggers & Non-Triggers

- **Use when:** Closing a completed/superseded project, finishing a major PR, or cleaning up `docs/1-projects/`.
- **Do NOT:** Bulk-move files into `docs/4-archives/projects/` without reading and distilling each project first.

## Extraction Matrix (What Goes Where)

| Content in Project Note | Destination | Formatting Rule |
| :--- | :--- | :--- |
| Architecture patterns, non-obvious gotchas, exact flags/commands, chart/version pins, rejected alternatives & *why* | `docs/3-resources/<tool>.md` | Update existing file (preserving useful sections) or create new file using the Resource template below. |
| Ongoing operational standards, security invariants, scope shifts, active project lists | `docs/2-areas/<area>.md` | Converge into parent `related_areas`; remove archived project from active lists. |
| Major chronological milestones & era shifts | `docs/3-resources/project-timeline.md` | Anchor strictly to real dates & commit SHAs from `git log`. |
| Raw debug transcripts, scratch checklists, obsolete PR links, one-off commands | Stay in `docs/4-archives/projects/<project>.md` | Do **not** copy noise into `3-resources/`. |

## Resource Note Template (`docs/3-resources/<tool>.md`)

```markdown
---
type: resource
description: One-sentence summary of reusable tool/domain reference knowledge.
related_projects:
  - <active-project-basename> # only non-archived projects
related_areas:
  - <existing-area-basename>
---

# <Tool / Pattern Name>

## Overview
<What role it plays in infra-bootstrap-tools.>

## Architecture & Usage in This Repo
<Concrete paths, key contracts, and minimal working commands.>

## Gotchas & Lessons Learned
- **<Issue>:** <Symptom, root cause, and exact fix.>

## References
- <Links to live repo files, website docs, or official upstream docs.>
```

## Executable Step-by-Step Procedure

1. **Read everything in scope:**
   - Read `docs/1-projects/<project>.md` and every file inside `docs/1-projects/<project>/` if that folder exists.
2. **Distill into `docs/3-resources/`** following the Extraction Matrix (concise, high-signal, zero raw logs).
3. **Converge into `docs/2-areas/`:** Update every Area listed in the project's `related_areas` if standards, invariants, or active project lists changed.
4. **Update `docs/3-resources/project-timeline.md`** if the project represents a major architectural milestone (verify date/SHA via `git log`).
5. **Archive the originals with `git mv`:**
   ```bash
   mkdir -p docs/4-archives/projects
   git mv docs/1-projects/<project>.md docs/4-archives/projects/
   # If a companion folder exists:
   git mv docs/1-projects/<project> docs/4-archives/projects/
   ```
6. **Find & repair stale back-references across active PARA dirs:**
   ```bash
   grep -rn "<project>" docs/1-projects/ docs/2-areas/ docs/3-resources/ || echo "no_stale_refs"
   ```
   Replace archived slugs in `related_projects:` with active successors (or remove them if none apply).
7. **Sync `docs/README.md`:** Remove `<project>` from `1-projects/` and add any newly created `docs/3-resources/*.md` file.
8. **Verify:**
   ```bash
   ./docs/validate-links.sh
   ```
   Must exit `0` (`✅ All cross-references are valid!`).

## Anti-Patterns (Avoid)

- **Archive-and-forget:** Moving notes without extracting gotchas, decisions, and rejected alternatives.
- **Dump-instead-of-distill:** Copying raw chat logs or full task checklists into `3-resources/`.
- **Broken back-references:** Leaving archived project slugs inside `related_projects` of `1-projects/`, `2-areas/`, or `3-resources/`.

## Exit Checklist

- [ ] Every durable lesson/gotcha/decision extracted into `docs/3-resources/`
- [ ] All parent `docs/2-areas/` updated (Area Convergence complete)
- [ ] Project note & subfolder moved via `git mv` into `docs/4-archives/projects/`
- [ ] `grep -rn "<project>" docs/1-projects/ docs/2-areas/ docs/3-resources/` returns zero stale frontmatter links
- [ ] `docs/README.md` updated and `./docs/validate-links.sh` exited `0`
