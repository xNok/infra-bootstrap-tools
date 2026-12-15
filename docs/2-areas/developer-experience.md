---
type: area
description: Hermetic Nix toolchains, Gruntwork Boilerplate scaffolding, Changesets releases, Kind CI, and Agent Skills for ergonomic DevXP.
related_projects:
  - 2027-flux-devsecops-platform
  - slsa-release-attestation-plan
  - cncf-landscape-a-to-z
related_resources:
  - nix
  - boilerplate
  - changesets
  - github-actions-ci
  - flux
  - kubeopencode
---

# Developer Experience

## Overview

Developer Experience ensures contributors and adopters can build, validate, release, and consume `infra-bootstrap-tools` artifacts with minimal friction and \$0/month cloud overhead. We favor **hermetic Nix environments, standard native CLIs, versioned Boilerplate templates, and Agent Skills** over maintaining fragile custom bash wrappers (`ibt`).

## Scope

- **Hermetic Toolchains (`flake.nix`):** Task-focused Nix shells (`.#ansible`, `.#flux`, `.#docs`, `.#full`) plus `.devcontainer/` and `bin/nix/pkgs/kubeztl.nix`.
- **Scaffolding (`.boilerplates/`):** Version-pinned Gruntwork Boilerplate templates for roles, stacks, and upcoming `infra-addon` / `k3s-fleet` generators.
- **Zero-Cost Verification:** Ephemeral Kind + local OCI registry tests (`make k3s-test`), Bats CI script tests, Conftest OPA policy checks, and `pre-commit` hooks (`yamllint`, `shellcheck`, `ansible-lint`).
- **Automated Releases & Docs (`RELEASE.md`):** Hierarchical Changesets managing Ansible Galaxy, GHCR OCI bundles, Docker images, Stacks, Terraform, Boilerplates, and generated Hugo release pages (`website/`).
- **Content & Visibility:** Turning verified engineering artifacts into practitioner case studies via `website/` and `cncf-landscape-a-to-z`.

## Active & Planned Initiatives

1. **[2027 Flux DevSecOps Platform](../1-projects/2027-flux-devsecops-platform.md)** (Project 4: Operational UI & Modern DevXP)
2. **[SLSA Attestation & Release Artifact Tracking Plan](../1-projects/slsa-release-attestation-plan.md)**
3. **[CNCF Landscape A-to-Z](../1-projects/cncf-landscape-a-to-z.md)**
