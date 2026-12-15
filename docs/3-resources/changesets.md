---
type: resource
description: Automated versioning and changelog management for monorepos with an emphasis on human intent.
related_projects:
  - 2027-flux-devsecops-platform
  - slsa-release-attestation-plan
related_areas:
  - developer-experience
---

# Changesets

## Overview

Changesets is a tool designed to manage versioning and changelogs in monorepos. Unlike tools that rely solely on parsing commit messages (like `semantic-release`), Changesets uses small, temporary markdown files to record a developer's intent regarding a future release. This ensures that changelogs are human-readable and that version bumps are deliberate.

## Key Features

- **Intent-Based**: Developers explicitly choose the version bump type (major, minor, patch) and write the changelog entry at the time of the change.
- **Monorepo First**: Excellent support for multiple packages within a single repository, handling internal dependency updates automatically.
- **Asynchronous Workflow**: Changesets are committed with the code but not "consumed" until the release phase.
- **Automated Version PRs**: The Changesets GitHub Action automatically creates and updates a "Version Packages" PR that aggregates all pending changes.
- **Polyglot Support**: While written in Node.js, it can manage any project that uses a `package.json` for metadata, including Ansible collections and Python packages.

## Core Workflow

### 1. Adding a Change
When a developer completes a task, they run:
```bash
npx changeset add
```
They select the affected packages, the bump type, and provide a summary. This creates a `.md` file in the `.changeset/` directory.

### 2. The Versioning Phase
When ready to release, the pending changesets are "consumed":
```bash
npx changeset version
```
This updates the `package.json` files and prepends entries to `CHANGELOG.md` files. In this project, this is handled automatically via a GitHub Action that opens a PR.

### 3. The Publish Phase
Once the version PR is merged, the packages are published:
```bash
npx changeset publish
```
In our polyglot setup, we use `changeset publish` to generate Git tags, which then trigger specialized GitHub workflows for Ansible Galaxy, Python/PyPI, or Docker Stack zipping.

## Use in This Project

We use Changesets to coordinate releases across three distinct ecosystems:

- **Ansible**: Managed via `ansible/package.json`. Triggers `ansible-collection-infra-bootstrap-tools@*` tags.
- **Python (Agentic)**: Managed via `agentic/package.json`. Triggers `infra-bootstrap-tools-agentic@*` tags.
- **Docker Stacks**: Managed via `stacks/package.json`. Triggers `infra-bootstrap-tools-stacks@*` tags.

## Configuration Highlights

Our configuration in `.changeset/config.json` includes:
- `privatePackages.tag: true`: Ensures that even packages marked as private (not for npm) get Git tags for our custom CI triggers.
- `access: "restricted"`: Prevents accidental publishing to the public npm registry.
- `baseBranch`: Set to `main`.

## Common Commands

```bash
# Record a new change
npx changeset add

# Check status of pending changes
npx changeset status

# Preview version bumps without consuming changesets
npx changeset version --snapshot
```

## Multi-Domain Publish Targets & Edge Cases

Because `changeset publish` targets npm, we rely on `changeset tag` (with `privatePackages.tag: true`) and dedicated GitHub Actions workflows triggered per domain:

- **Ansible Collection (`ansible/`):** Strips workspace tag prefix (or matches `v*`), updates `ansible/galaxy.yml` via `bin/ci/update-galaxy-version.sh`, builds tarball, signs with `cosign sign-blob`, and publishes to Ansible Galaxy (`xnok.infra_bootstrap_tools`).
- **Kubernetes OCI (`kubernetes/`):** Publishes versioned Flux OCI manifests (`kubernetes-infra-addons@*`, `kubernetes-apps@*`, `kubernetes-fleet@*`) to GHCR and signs OCI digests with `cosign`.
- **Docker Images, Python, Stacks, Terraform & Boilerplates:** Multi-arch Docker builds on GHCR, `.whl`/sdist releases, stack `.zip` bundles, source Git tags for `terraform/*`, and pinned remote template tags (`infra-bootstrap-tools-boilerplates@*`) for `.boilerplates/`.
- **Release Pages (`website/content/en/docs/releases/`):** Automated changelog/artifact summary pages generated via `bin/ci/generate-release-pages.sh`.

### Hard-Won Versioning Edge Cases
1. **Separate native manifests from `package.json`:** Changesets bumps `package.json` solely for version tracking and changelogs; workflows dynamically sync versions into `galaxy.yml` / `pyproject.toml` at release time.
2. **Prefix stripping:** Multi-package domains use `<workspace>@<version>` tags; publish workflows strip `${TAG#*@}` before passing semver strings to Galaxy/Docker/PyPI.
3. **Recovery from failed publish after tag creation:** Every publish workflow supports `workflow_dispatch` with a `release_tag` input so maintainers can re-run publishing for an existing tag after token/outage fixes without creating a dummy version bump.

## Resources

### Internal Documentation
- [Root RELEASE.md](../../RELEASE.md)
- [SLSA Attestation & Release Artifact Tracking Plan](../1-projects/slsa-release-attestation-plan.md)
- [Blog: Intentional Releases](../../website/content/en/blog/intentional-releases-changesets.md)

### External Links
- [Official Changesets Repository](https://github.com/changesets/changesets)
- [Changesets Documentation](https://github.com/changesets/changesets/blob/main/docs/README.md)

## Related Resources

- [Nix](./nix.md) - Provides the Node.js environment needed to run Changesets.
- [Developer Experience Area](../2-areas/developer-experience.md) - The primary context for release automation.
