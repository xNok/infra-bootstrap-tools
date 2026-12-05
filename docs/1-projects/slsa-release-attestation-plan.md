---
type: project
status: proposed
description: Next-phase exploration plan for SLSA build provenance attestations, SBOM generation, and machine-readable release artifact tracking across every monorepo domain
related_projects:
  - floating-tags-slsa-validation
  - changeset-release-mgmt
  - winter-cleanup
related_areas:
  - security-identity
  - developer-experience
---

# SLSA Attestation & Release Artifact Tracking Plan

## 1. Context & Motivation

With hierarchical Changesets versioning and keyless Sigstore **Cosign** signing in place across our release pipelines, every published binary/OCI artifact has a verifiable cryptographic signature. However, signatures alone only answer *"Who signed this?"* — not *"How, where, and from which exact source inputs was it built?"* or *"Which exact artifacts and digests belong to a given domain release?"*

This document outlines the next-phase plan to add **SLSA v1.0 Build Provenance Attestations** and **domain-wide Release Artifact Tracking**.

---

## 2. Domain Artifact & Attestation Matrix

| Domain | Artifact(s) Produced | Current Signing | Target SLSA Attestation | Target Artifact Tracking Record |
| :--- | :--- | :--- | :--- | :--- |
| **Ansible** (`ansible-collection-infra-bootstrap-tools`) | `xnok-infra_bootstrap_tools-<ver>.tar.gz` | `cosign sign-blob` (`.sigstore.json`) | `actions/attest-build-provenance` + SBOM (`syft`) | Release manifest entry (tag, commit SHA, SHA-256, Galaxy URL, bundle URL) |
| **Agentic** (`infra-bootstrap-tools-agentic`) | `.whl` + `.tar.gz` sdist | `cosign sign-blob` (`.sigstore.json`) | `actions/attest-build-provenance` + CycloneDX SBOM | Release manifest entry (wheel/sdist SHA-256, PyPI/GH Release URLs, bundle URLs) |
| **Stacks** (`infra-bootstrap-tools-stacks`) | Individual & bundled `.zip` archives | `cosign sign-blob` (`.sigstore.json`) | `actions/attest-build-provenance` | Release manifest entry per stack zip (SHA-256, bundle URL) |
| **Kubernetes** (`kubernetes-apps`, `kubernetes-infra-addons`, `kubernetes-fleet`) | Flux OCI manifests (`ghcr.io/xnok/manifests/kubernetes/*`) | `cosign sign` on OCI digest | `cosign attest` (SLSA v1.0 predicate) + OCI referrers | Digest lock / manifest (`oci://...@sha256:...`, git SHA, attestation ref) |
| **Docker Images** (`caddy`, `openziti-bootstrap`) | Multi-arch OCI images on `ghcr.io` | `cosign sign` on image digest | `docker/build-push-action` `provenance: mode=max` + `sbom: true` + `actions/attest-build-provenance` | Image digest + Rekor transparency log URL + attestation digest |
| **Terraform** (`infra-bootstrap-tools-terraform`) | Source-only Git tags (`terraform-*@<ver>`) | Git tag | Signed git tag / optional module `.tar.gz` + provenance | Git tag + commit SHA + module tree SHA-256 |
| **Boilerplates** (`infra-bootstrap-tools-boilerplates`) | Remote template Git tags (`?ref=...`) | Git tag | Signed git tag / optional template bundle provenance | Git tag + commit SHA + template tree SHA-256 |

---

## 3. Phased Execution Plan

### Phase 1: Build-Time SLSA v1.0 Provenance & SBOMs
1. **GitHub Artifact Attestations (`actions/attest-build-provenance`)**:
   - Grant `attestations: write` and `id-token: write` to `release-ansible.yml`, `release-python.yml`, `release-stacks.yml`, and `release-docker.yml`.
   - Generate SLSA v1.0 provenance attestations linked to the exact artifact SHA-256 digest and workflow run.
2. **OCI Attestations for Kubernetes Flux Artifacts & Docker Images**:
   - Enable native BuildKit SLSA provenance (`provenance: mode=max`, `sbom: true`) in `release-docker.yml` alongside Cosign signing.
   - Attach CycloneDX/SPDX SBOMs and SLSA provenance predicates to Flux OCI artifacts in `bin/ci/release-kubernetes.sh` via `cosign attest`.
3. **Optional Archive Packaging for Source-Only Domains**:
   - Evaluate whether `terraform/` modules and `.boilerplates/` should also publish signed release tarballs to GitHub Releases so `actions/attest-build-provenance` can attest them directly.

### Phase 2: Machine-Readable Release Artifact Tracking
1. **Per-Release Artifact Manifest (`release-manifest.json`)**:
   - Define a standard JSON schema tracking:
     - `domain`, `package`, `version`, `tag`, `git_sha`, `published_at`
     - `artifacts[]`: `{ name, uri, sha256, cosign_bundle_uri, attestation_uri, sbom_uri }`
   - Emit `release-manifest.json` from a shared helper (`bin/ci/lib/write-release-manifest.sh`) and upload it as a GitHub Release asset (or store an index in `website/data/releases/` / GHCR OCI artifact).
2. **Website Integration**:
   - Extend `bin/ci/generate-release-pages.sh` to ingest release manifests (or query GitHub Releases / OCI tags during scheduled or release-triggered website builds) so every domain page displays live artifact digests, downloadable bundles, Cosign verification snippets, and SLSA attestation links.

### Phase 3: Consumer & Cluster-Side Verification
1. **CLI Verification Helpers**:
   - Document and script verification commands (`gh attestation verify <artifact> --owner xNok`, `cosign verify`, `cosign verify-blob`) on the website Releases pages.
2. **Cluster Admission & GitOps Enforcement** (connects with `floating-tags-slsa-validation`):
   - Configure Flux `OCIRepository.spec.verify` (Cosign provider) for `kubernetes-infra-addons` and `kubernetes-apps`.
   - Enforce Kyverno `ClusterPolicy` rules (`verifyImages` with `attestations`) on the K3s cluster to verify SLSA provenance on both internal (`ghcr.io/xnok/*`) and upstream (`quay.io/kubeopencode/*`) images.

---

## 4. Open Questions & Risks
1. **GitHub Attestation Storage & Retention**: Public repositories receive GitHub Artifact Attestations for free, while private/fork workflows may have retention or visibility caveats; confirm behavior for `xNok/infra-bootstrap-tools`.
2. **Nix Hermeticity vs SLSA Level 3**: Our release workflows build inside `nix develop` on GitHub-hosted runners (`actions/attest-build-provenance` provides SLSA Build L2/L3 depending on reusable vs inline generator). Decide whether `slsa-github-generator` or GitHub's native `actions/attest-build-provenance` + `flake.lock` pinning best balances security and maintainability.
3. **Source-Only Domains (`terraform`, `boilerplates`)**: Determine whether signed Git tags + commit SHAs are sufficient or if immutable archive tarballs should be published alongside tags.
