---
type: resource
description: GitHub Actions runner optimization, Conftest/OPA CI security policies, PR deployment lock hardening, and bin/ci Bats test architecture.
related_projects:
  - 2027-flux-devsecops-platform
  - slsa-release-attestation-plan
related_areas:
  - developer-experience
  - security-identity
---

# GitHub Actions CI & Policy-as-Code

## Overview

`infra-bootstrap-tools` treats CI/CD workflows with the same Policy-as-Code rigor as infrastructure manifests, combining **Conftest/OPA Rego policies** (`policies/ci/`), extracted testable shell scripts (`bin/ci/` + **Bats**), and aggressive runner-minute optimizations to sustain a **\$0/month** CI budget.

---

## 1. Runner-Minute Optimization Patterns

1. **Guard interactive Nix `shellHook` steps with `CI`:**
   When a job uses `defaults.run.shell: nix develop .#<shell> --command bash -eo pipefail {0}`, **every `run:` step** evaluates `shellHook`. Wrapping `tenv tf install`, `pip install`, `ansible-galaxy install`, and `pre-commit install` behind `if [ -z "${CI:-}" ]; then ... fi` in `bin/nix/common.nix` prevents 45–90s of wasted network setup per step.
2. **Use native runners where Nix isn't needed:**
   Workflows that only run `docker/build-push-action` + `cosign` (`release-docker.yml`) or Changesets on Node (`release-changeset.yml`) skip Nix installation (`DeterminateSystems/nix-installer-action`) to save 60–120s per job.
3. **Concurrency cancellation & isolated Pages queues:**
   Standardize `concurrency: { group: ..., cancel-in-progress: ${{ github.ref != 'refs/heads/main' }} }`, and isolate PR website validation (`website-${{ github.ref }}`) so PRs never block the production `"pages"` deployment queue.
4. **Tight triggers & sequential OCI publishing:**
   - Remove `pull_request` `edited` event triggers and ignore `docs/**` / `**.md` where code isn't touched.
   - Consolidate multi-target Flux OCI pushes (`flux-oci-publish.yml`) into one runner job to avoid paying Nix/VM startup 4x.
   - Set explicit `retention-days` on `actions/upload-artifact` instead of defaulting to 90 days.

---

## 2. Conftest / OPA CI Security Suite (`policies/ci/`)

Every `.github/workflows/*.yml` and `.github/actions/**/action.y*ml` is validated via `conftest` (in CI and `.pre-commit-config.yaml`):

- **`pinned_actions.rego`:** Requires third-party actions to be pinned to full 40-character commit SHAs rather than mutable `@v4` tags.
- **`enforce_permissions.rego` / `job_permissions.rego`:** Enforces top-level `permissions: contents: read` (default-deny), elevating write scopes strictly per job.
- **`enforce_concurrency.rego`:** Requires concurrency groups with cancellation on PRs.
- **`job_timeout.rego`:** Requires explicit `timeout-minutes` on every job to prevent runaway runner spend.
- **`inline_scripts.rego` & `no_script_injection.rego`:** Prohibits multiline inline shell blocks inside YAML `run:` steps (forcing extraction into `bin/ci/` scripts tested with Bats) and blocks unsafe `${{ ... }}` expression interpolation in shell strings.
- **`no_pr_publish.rego`:** Forbids pushing OCI/container/package artifacts to registries on `pull_request` events.
- **`limit_retention.rego`:** Enforces explicit `retention-days` on uploaded CI artifacts.

---

## 3. PR Lock & Untrusted Fork Hardening

Lessons from fixing `github-actions[bot]` 403 deployment lock failures:
- **Job-level `contents: write`:** Keep workflow-level `contents: read` and grant `contents: write` strictly to the `lock` job pushing to `lock-branch`.
- **Restore trusted scripts from `main`:** Live deployment jobs check out composite actions from `default_branch` (`main`) and run `bin/ci/restore-scripts-from-main.sh` before executing playbooks with environment secrets (`OP_SERVICE_ACCOUNT_TOKEN`, `ANSIBLE_INVENTORY`).
- **Fork guards & environment protection:** Gate deployment/lock jobs with `github.event_name != 'pull_request' || github.event.pull_request.head.repo.full_name == github.repository` and GitHub Environments (`cluster-k3s`, `cluster-kind`, `cluster-infra-addons`).
- **Testable CI scripts (`bin/ci/` + `bin/tests/ci/`):** Extracted workflow logic is unit-tested via Bats (`bin/ci/lib/run-bats-tests.sh`).
