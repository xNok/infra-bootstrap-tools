---
name: para-express
description: >-
  Turn distilled PARA knowledge, verified projects, and git history into
  grounded public documentation, retrospective blog posts, or
  cncf-landscape-a-to-z content and newsletter items. Use when publishing to
  website/ or drafting external technical articles.
---

# PARA Express (E — Express)

Transform **distilled, verified repository knowledge** into authentic public docs, blog posts, and `cncf-landscape-a-to-z` content — never generic tutorials detached from real code or history.

## Triggers & Exact Output Locations

| Output Type | Target Path | Companion File to Update |
| :--- | :--- | :--- |
| Public documentation / runbook | `website/content/en/docs/<section>/<file>.md` | `website/data/en/docs/sidebar.yml` |
| Retrospective / case-study / roadmap blog post | `website/content/en/blog/<YYYY-MM-DD-slug>/index.md` | None (auto-indexed by Hugo) |
| CNCF Landscape A-to-Z article / newsletter item | `docs/1-projects/cncf-landscape-a-to-z/` playbooks | Update status & cross-links in `docs/1-projects/cncf-landscape-a-to-z.md` |

## Mandatory Pre-Write Grounding Protocol

Complete all 4 checks **before** drafting prose:

1. **Pull from distilled sources first:** Read the relevant `docs/3-resources/*.md` and `docs/1-projects/*.md`. If a critical fact is missing, capture/distill it in `docs/` first (`para-capture` / `para-distill`) rather than inventing prose.
2. **Ground dates & eras in Git:** If referencing history, timelines, or migrations, read `docs/3-resources/project-timeline.md` or run:
   ```bash
   git log --reverse --date=short --format='%ad %h %s'
   ```
   Never guess dates, versions, or commit order.
3. **Verify every referenced asset & command:**
   - Check embedded diagrams exist: `ls website/static/images/diagrams/`
   - Verify exact file paths, flags, and Make targets (`Makefile`, `README.md`, `RELEASE.md`) on disk.
4. **Label maturity honestly:** Explicitly separate **Live / Verified** vs. **In-Progress / Incomplete** (e.g., Auth0 OpenZiti OIDC) vs. **Planned** (future roadmap projects). Never describe planned or unverified work as shipped.

## Exact Hugo Frontmatter Templates

### Blog Post (`website/content/en/blog/<YYYY-MM-DD-slug>/index.md`)

```yaml
---
title: "Clear, Specific Technical Title"
date: YYYY-MM-DD
author: xNok
draft: false
summary: "One-to-two sentence concrete summary grounded in repo artifacts."
tags:
  - Kubernetes
  - GitOps
---
```

### Documentation Page (`website/content/en/docs/<section>/<file>.md`)

```yaml
---
title: "Concise Page Title"
slug: kebab-case-slug
description: "What operator or contributor task this page covers."
---
```

## Voice & Content Standards

- **First-person practitioner (`author: xNok`):** Direct, honest, concrete. Show trade-offs, what failed, and what was retired (e.g., `ibt`, `agentic/`, `palette-agent`) alongside what survived.
- **Concrete proof over fluff:** Link directly to real files, PRs, releases, and matching tool profiles on `cncf-landscape-a-to-z.com`.
- **Terminology consistency:** Say **project** (not "spike"). Use **Portainer** (already in this repo) as the UX benchmark rather than unrelated competitors.
- **Zero generic filler:** Cut introductory clichés and tutorial boilerplate already answered by official docs.

## Verification Gate

- [ ] Every embedded image path (`/images/diagrams/...`) resolves to an existing file under `website/static/`
- [ ] Every code path, flag, command, and date matches live repo / `git log`
- [ ] Maturity claims match reality (Live vs. In-Progress vs. Planned)
- [ ] Hugo builds cleanly (`nix develop .#docs --command hugo --source website --buildDrafts=false --destination /tmp/hugo-verify`) or `Deploy site to GitHub Pages / build` CI passes
- [ ] `./docs/validate-links.sh` exits `0` if any file under `docs/` was modified
