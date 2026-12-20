---
name: para-express
description: >-
  Turn distilled PARA knowledge, verified projects, and git history into
  grounded public documentation, retrospective blog posts, or
  cncf-landscape-a-to-z content and newsletter items. Use when publishing to
  website/ or drafting external technical articles.
---

# PARA Express (E — Express)

**Express** converts distilled, CI-verified engineering knowledge into authentic public artifacts — never generic tutorials detached from real repository state.

## When to Use

- Migrating refined knowledge from `docs/` into `website/content/en/docs/`.
- Writing a retrospective, architecture deep dive, or release/roadmap post in `website/content/en/blog/`.
- Preparing `cncf-landscape-a-to-z` articles, profiles, or newsletter material from verified work in this repo.

## Grounding Rules (Quality Bar)

1. **Pull From Distilled Sources First:**
   - Start from `docs/3-resources/*.md`, verified `docs/1-projects/*.md`, actual manifests/code, and `docs/3-resources/project-timeline.md` (for dates, eras, and commit anchors).
   - If you discover missing context while writing, capture/distill it in `docs/` first (`para-capture` / `para-distill`) instead of inventing prose.
2. **Verify Every Claim Against the Repo:**
   - Confirm exact file paths, flags, CLI commands, and diagram paths (e.g., `website/static/images/diagrams/*.png`).
   - Check `git log` whenever referencing timelines, migrations, or eras — never guess dates.
   - Explicitly distinguish **completed/live** work from **in-progress** work (e.g., Auth0 OIDC not yet finished) and **planned** future projects.
3. **Honor Positioning & Voice:**
   - Write in a crisp, direct, practitioner first-person tone (`author: xNok`) showing honest trade-offs and lessons learned (what worked, what didn't, and why).
   - Link directly to real files, PRs, releases, and companion CNCF tool profiles when relevant (`docs/1-projects/cncf-landscape-a-to-z.md`).
4. **Follow Hugo Conventions (`website/`):**
   - Blog posts live in `website/content/en/blog/<YYYY-MM-DD-slug>/index.md` with frontmatter: `title`, `date`, `author: xNok`, `draft`, `summary`, `tags`.
   - Docs live in `website/content/en/docs/` and must stay aligned with `website/data/en/docs/sidebar.yml`.
5. **Verify Before Opening a PR:**
   - Confirm embedded static assets exist under `website/static/`.
   - Build locally with `hugo` inside `nix develop .#docs` if available (or verify the GitHub Pages `build` workflow passes in CI).
   - Run `./docs/validate-links.sh` if `docs/` was touched.
