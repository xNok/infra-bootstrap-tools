---
type: project
status: active
description: Winter cleanup of repository root structure, gitignore hygiene, boilerplate templates, and hierarchical Changesets versioning
related_projects:
  - changeset-release-mgmt
related_areas:
  - developer-experience
---

# Winter Cleanup

## Overview

Repository-wide cleanup focused on:
1. Untracking `node_modules/` and fixing `.gitignore` hygiene.
2. Cleaning up misplaced files at the repository root.
3. Organizing `.boilerplates/` for Gruntwork Boilerplate remote template compatibility and Changesets tracking.
4. Establishing complete hierarchical Changesets versioning across all domains (`ansible`, `agentic`, `stacks`, `kubernetes`, `terraform`, `.boilerplates`) without a master umbrella version.
5. Synchronizing manifest versions and refreshing release documentation.

## Audit Findings

### 1. `node_modules/` & `.gitignore`
- `.gitignore` had a missing newline on line 25 (`node_modules/stacks/openziti/secrets/ziti_admin_password`), leaving both `node_modules/` (1,579 tracked files) and `stacks/openziti/secrets/ziti_admin_password` unignored.
- Nix `result` / `result-*` symlinks were also not ignored.

### 2. Root Structure
- `test_caddy.sh` and `test_xcaddy.sh` were placed at the repository root instead of `ansible/roles/docker_swarm_app_caddy/assets/`.
- `.gitpod.yml` is kept untouched for now (candidate for optional future retirement).

### 3. `.boilerplates/`
- Lacked a `README.md` and Changesets version tracking for remote template pinning (`?ref=<tag>`).
- `.boilerplates/stack/package.json` was placed outside `{{.Name}}/`, which would overwrite `stacks/package.json` when rendered into `./stacks`.
- `.boilerplates/stack/{{.Name}}/{{.Name}}.local.yaml` used deprecated Compose `version: "3.7"`.
- `website/content/en/docs/tools/boilerplate.md` referenced `--var role_name=...` instead of `--var Name=...`.

### 4. Hierarchical Versioning & Manifest Sync
- `ansible/package.json` was missing `ansible-role-terraform-gcp` in `dependencies` and had a redundant nested `workspaces` field.
- `stacks/package.json` had a redundant nested `workspaces` field.
- `kubernetes/` lacked a parent `kubernetes/package.json` and `kubernetes/fleet/package.json`.
- `terraform/` (`terraform-aws-instance`, `terraform-digitalocean-droplet`) had no Changesets `package.json` tracking.
- `ansible/galaxy.yml` (`1.0.7`) and `agentic/pyproject.toml` (`0.1.0`) drifted behind their `package.json` versions (`1.2.2` and `0.1.2`).
- `.github/workflows/release.yml` was missing `permissions` on `publish-kubernetes-apps`.
- `RELEASE.md` and `docs/1-projects/changeset-release-mgmt.md` referenced legacy workflow names and tag formats.

## Decisions
- **Root cascading:** Do NOT wire domain packages into root `package.json` `dependencies`; keep versioning per domain.
- **Root scripts:** Move `test_caddy.sh` and `test_xcaddy.sh` to `ansible/roles/docker_swarm_app_caddy/assets/`.
- **`.gitpod.yml`:** Keep untouched for now.
- **New Changesets packages:** Track `kubernetes/` (parent + `fleet`), `terraform/` (parent + 2 modules), and `.boilerplates/`.
- **`.articles/` & `.jules/`:** Archive `.articles/` to `docs/4-archives/articles/` and delete `.jules/`.

## Execution Checklist
- [x] Rebase `let_go_some_cleanup` onto `origin/main`
- [x] Fix `.gitignore` and untrack `node_modules/` (`0` tracked files remaining)
- [x] Relocate `test_caddy.sh` and `test_xcaddy.sh` and update doc references
- [x] Archive `.articles/` to `docs/4-archives/articles/` (updating `README.md`) and remove `.jules/`
- [x] Fix `.boilerplates/` layout, add `README.md` + `package.json`, fix website boilerplate doc
- [x] Wire hierarchical `package.json` files for `ansible`, `stacks`, `kubernetes`, `terraform`, `.boilerplates`, sync manifests, and fix `release.yml`
- [x] Update `RELEASE.md` and `docs/1-projects/changeset-release-mgmt.md`
- [x] Verify `git ls-files node_modules`, workspace discovery (32 packages), and `changeset status`
