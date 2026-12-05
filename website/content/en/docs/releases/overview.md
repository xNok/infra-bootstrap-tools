---
title: "Releases & Changelogs"
slug: overview
description: "Per-domain release versions, changelogs, and Cosign signature verification for infra-bootstrap-tools."
tags:
  - releases
  - changelog
  - changesets
  - cosign
---

`infra-bootstrap-tools` uses **per-domain hierarchical versioning** managed by [Changesets]({{< relref "../tools/changesets.md" >}}). Each domain is versioned independently, and updates to child packages cascade a patch bump to their parent domain.

## Domain Release Matrix

| Domain | Parent Package | Version | Sub-packages | Publish Target | Cosign Signing | Changelog |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Ansible Collection** | `ansible-collection-infra-bootstrap-tools` | `1.2.2` | 18 | Ansible Galaxy + GitHub Releases | Keyless blob (`.sigstore.json`) | [View]({{< relref "./ansible.md" >}}) |
| **Kubernetes & GitOps** | `infra-bootstrap-tools-kubernetes` | `0.1.0` | 3 | GHCR Flux OCI (`ghcr.io/xnok/manifests/kubernetes/*`) | Keyless OCI signature | [View]({{< relref "./kubernetes.md" >}}) |
| **Docker Stacks** | `infra-bootstrap-tools-stacks` | `1.0.4` | 3 | GitHub Releases (`.zip` bundles) | Keyless blob (`.sigstore.json`) | [View]({{< relref "./stacks.md" >}}) |
| **Agentic Automation** | `infra-bootstrap-tools-agentic` | `0.1.2` | 0 | GitHub Releases (wheel + sdist) | Keyless blob (`.sigstore.json`) | [View]({{< relref "./agentic.md" >}}) |
| **Terraform Modules** | `infra-bootstrap-tools-terraform` | `0.1.0` | 2 | Git Tags & Changelogs | Git tag history | [View]({{< relref "./terraform.md" >}}) |
| **Boilerplates** | `infra-bootstrap-tools-boilerplates` | `0.1.0` | 0 | Git Tags (Remote Templates `?ref=`) | Git tag history | [View]({{< relref "./boilerplates.md" >}}) |

## Verifying Release Signatures

Release archives and OCI artifacts are signed in GitHub Actions via Sigstore **Cosign** keyless OIDC signing:

```bash
# Verify a GitHub Release archive (.tar.gz, .whl, .zip) using its .sigstore.json bundle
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
