---
name: para-distill
description: >-
  Extract enduring technical lessons, gotchas, architectural decisions, and
  runbooks from completed or superseded projects into docs/3-resources/ and
  docs/2-areas/ before archiving. Use when closing a project, finishing a major
  PR, or cleaning up docs/1-projects/.
---

# PARA Distill (D — Distill)

Never let knowledge die inside `docs/4-archives/`. **Distill first, archive second** so every completed project permanently upgrades the repository's shared understanding.

## When to Use

- Closing a finished or superseded project in `docs/1-projects/`.
- Cleaning up `docs/1-projects/` after major milestones or PR merges.
- Turning raw debugging logs and implementation notes into durable reference docs.

## Mandatory Distill-Before-Archive Workflow

1. **Read Everything in Scope:**
   - Read the root project note `docs/1-projects/<project>.md` and every file inside `docs/1-projects/<project>/` if the folder exists.
2. **Distill into `docs/3-resources/` (Tool & Pattern Knowledge):**
   - Extract **only durable value**: architectural decisions, non-obvious gotchas, exact commands/flags, configuration contracts, trade-offs evaluated (and *why* rejected options lost), and links to live code paths.
   - Update the matching `docs/3-resources/<tool>.md` (preserving existing useful sections).
   - If a core platform tool lacks a resource file, create `docs/3-resources/<tool>.md` with valid `type: resource` frontmatter (`related_projects`, `related_areas`).
3. **Converge into `docs/2-areas/` (Area Convergence Rule):**
   - Update every parent Area listed in `related_areas` if operational standards, scope, responsibilities, or active project lists changed.
   - Remove the archived project from the Area's `related_projects` list and active summaries.
4. **Archive the Original Notes:**
   - Move `docs/1-projects/<project>.md` (and `docs/1-projects/<project>/` if present) with `git mv` into `docs/4-archives/projects/`.
5. **Repair Cross-References & Index:**
   - Check remaining files in `docs/1-projects/`, `docs/2-areas/`, and `docs/3-resources/` for stale `related_projects` references pointing to the archived project and update them to active successors.
   - Update `docs/README.md` (add any new resource files; remove archived project from `1-projects/`).
6. **Verify:**
   - Run `./docs/validate-links.sh` and confirm it exits `0` (`✅ All cross-references are valid!`).
