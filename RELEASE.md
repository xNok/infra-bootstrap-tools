# Release Management for infra-bootstrap-tools Monorepo

This document describes the release and versioning architecture for the `infra-bootstrap-tools` monorepo, managed with [Changesets](https://github.com/changesets/changesets) and Yarn workspaces.

## Overview

The monorepo uses **per-domain hierarchical versioning**:
- Each top-level domain (`ansible`, `agentic`, `stacks`, `kubernetes`, `terraform`, `.boilerplates`) is versioned independently (no global umbrella bump on root `package.json`).
- Composite domains (`ansible`, `stacks`, `kubernetes`, `terraform`) declare their child workspaces in `dependencies` with `updateInternalDependencies: "patch"` in [`.changeset/config.json`](.changeset/config.json), so bumping a child automatically cascades a patch bump and changelog entry to its parent domain.

## Package Hierarchy

| Domain | Parent Package (`tag` prefix) | Child Packages | Publish Target |
| :--- | :--- | :--- | :--- |
| **Ansible** | `ansible-collection-infra-bootstrap-tools` (`ansible/`) | `ansible/roles/*` (`ansible-role-*`, 18 roles) | Ansible Galaxy + GitHub Release tarball |
| **Agentic** | `infra-bootstrap-tools-agentic` (`agentic/`) | — | GitHub Releases (wheel & sdist) |
| **Stacks** | `infra-bootstrap-tools-stacks` (`stacks/`) | `stacks/*` (`docker-stack-n8n`, `docker-stack-openziti`, `docker-stack-prefect`) | GitHub Releases (zip archives) |
| **Kubernetes** | `infra-bootstrap-tools-kubernetes` (`kubernetes/`) | `kubernetes-apps`, `kubernetes-fleet`, `kubernetes-infra-addons` | GHCR Flux OCI artifacts (`kubernetes-apps@*`, `kubernetes-infra-addons@*`) |
| **Terraform** | `infra-bootstrap-tools-terraform` (`terraform/`) | `terraform-aws-instance`, `terraform-digitalocean-droplet` | Git tag + Changelog (version-tracked) |
| **Boilerplates** | `infra-bootstrap-tools-boilerplates` (`.boilerplates/`) | — | Git tag (`?ref=` for remote Gruntwork templates) |
| **Docker Images** | `caddy@*`, `openziti-bootstrap@*` | — | GHCR container registry (cosign-signed) |

All packages are marked `"private": true` with `privatePackages: { "version": true, "tag": true }` so Changesets skips npm publishing while still bumping versions, updating `CHANGELOG.md` files, and creating `<package-name>@<version>` Git tags and GitHub Releases.

## Workflows

Tag pushes are routed by the central orchestrator [`.github/workflows/release.yml`](.github/workflows/release.yml):

- [`.github/workflows/release-changeset.yml`](.github/workflows/release-changeset.yml): Runs on push to `main`; creates/updates the "Version Packages" PR and publishes tags/releases via `yarn release` when merged.
- [`.github/workflows/release-ansible.yml`](.github/workflows/release-ansible.yml): Triggered by `ansible-collection-infra-bootstrap-tools@*`; updates `ansible/galaxy.yml`, builds the collection, signs the `.tar.gz` with Cosign (`sign-release-blob.sh`), publishes to Ansible Galaxy, and uploads the tarball + `.sigstore.json` bundle to GitHub Releases.
- [`.github/workflows/release-python.yml`](.github/workflows/release-python.yml): Triggered by `infra-bootstrap-tools-agentic@*`; updates `agentic/pyproject.toml`, builds wheel/sdist, signs artifacts with Cosign (`sign-release-blob.sh`), and uploads distributions + `.sigstore.json` bundles to GitHub Releases.
- [`.github/workflows/release-stacks.yml`](.github/workflows/release-stacks.yml): Triggered by `infra-bootstrap-tools-stacks@*`; packages individual and bundled stack zips, signs `.zip` archives with Cosign (`sign-release-blob.sh`), and uploads archives + `.sigstore.json` bundles to GitHub Releases.
- [`.github/workflows/release-kubernetes.yml`](.github/workflows/release-kubernetes.yml): Triggered by `kubernetes-infra-addons@*` or `kubernetes-apps@*`; publishes Flux OCI artifacts to GHCR and signs them with Cosign (`cosign sign --yes`).
- [`.github/workflows/release-docker.yml`](.github/workflows/release-docker.yml): Triggered by `caddy@*` or `openziti-bootstrap@*`; builds, pushes, and cosign-signs Docker images to GHCR.

## Verifying Cosign Release Signatures

All release artifacts use Sigstore **Cosign** keyless OIDC signing tied to GitHub Actions (`id-token: write`):

```bash
# Verify a GitHub Release archive (.tar.gz, .whl, .zip)
cosign verify-blob \
  --bundle <artifact>.sigstore.json \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity-regexp "^https://github.com/xNok/infra-bootstrap-tools/" \
  <artifact>

# Verify an OCI container image or Kubernetes Flux OCI artifact
cosign verify \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity-regexp "^https://github.com/xNok/infra-bootstrap-tools/" \
  ghcr.io/xnok/<image-or-manifest>@sha256:<digest>
```

## Release Process

### Step 1: Create a Changeset

When making changes to any package, create a changeset file to describe the changes:

```bash
yarn changeset
```

Follow the prompts to:
1. Select which packages are affected
2. Choose the version bump type (`major`, `minor`, or `patch`)
3. Write a summary of the changes

This creates a markdown file in `.changeset/` that will be committed with your changes.

**Example changeset file** (`.changeset/my-feature.md`):
```markdown
---
"infra-bootstrap-tools-agentic": minor
"docker-stack-n8n": patch
---

Add new workflow automation feature and update n8n stack configuration
```

### Step 2: Open a Pull Request

Commit the changeset file along with your code changes and open a PR targeting `main`.

### Step 3: Merge to Main

When your PR is merged to `main`, `.github/workflows/release-changeset.yml` automatically:
1. Creates or updates a "Version Packages" PR
2. Bumps versions in affected `package.json` files (and cascades patch bumps to parent domain packages)
3. Updates `CHANGELOG.md` files
4. Removes consumed changeset files

### Step 4: Merge Version Packages PR

When the "Version Packages" PR is merged:
1. `yarn release` (`changeset version && changeset publish`) skips npm publish (`"private": true`)
2. Creates Git tags (`<package-name>@<version>`) and GitHub Releases
3. Triggers `.github/workflows/release.yml`, which dispatches to the matching package publishing workflow

## Manual Package Publishing

If automatic publishing fails or needs re-running, trigger the reusable workflows manually:

```bash
# Ansible Collection
gh workflow run release-ansible.yml -f release_tag=ansible-collection-infra-bootstrap-tools@1.2.2

# Python Package
gh workflow run release-python.yml -f release_tag=infra-bootstrap-tools-agentic@0.1.2

# Docker Stacks
gh workflow run release-stacks.yml -f release_tag=infra-bootstrap-tools-stacks@1.0.4
```

## Troubleshooting

- **Changeset not creating Version PR**: Ensure changeset files are properly formatted and package names match `package.json` `"name"` fields.
- **Cascading bump not happening**: Verify the child package is listed in its parent domain's `package.json` `dependencies` with the exact current version.
- **Workflow not triggering**: Verify the tag prefix matches the conditions in `.github/workflows/release.yml` (`<package-name>@<version>`).

## References

- [Changesets Documentation](https://github.com/changesets/changesets)
- [Changesets GitHub Action](https://github.com/changesets/action)
- [Semantic Versioning](https://semver.org/)
