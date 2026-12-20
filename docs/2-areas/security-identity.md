---
type: area
description: Zero-trust networking, admission policy enforcement, secrets management, and SLSA/Cosign supply chain security across the platform.
related_projects:
  - 2027-flux-devsecops-platform
  - declarative-openziti-services
  - floating-tags-slsa-validation
  - slsa-release-attestation-plan
related_resources:
  - openziti
  - kyverno
  - external-secrets-operator
  - github-actions-ci
  - flux
---

# Security & Identity

## Overview

Security & Identity governs defense-in-depth across host, network, identity, secrets, and software supply chain. While Docker Swarm uses host firewalls, Caddy OAuth, and rotated Docker secrets, the **Dark K3s** track leverages Kubernetes operators to enforce automated mTLS, admission control, zero-trust overlay access, and cryptographic artifact verification.

## Scope

- **Zero-Trust Perimeter (OpenZiti):** Binding the K3s API strictly to `127.0.0.1` (`k3s.ziti`) and exposing admin/agent UIs exclusively through the OpenZiti overlay (`kubeztl`, single-router key pattern, External JWT Signers via Keycloak/Auth0).
- **PKI & Workload Trust:** Automated certificates and cross-namespace CA distribution via `cert-manager` and `trust-manager`.
- **Policy & Admission Control:**
  - Pre-merge **Conftest/OPA** policies (`policies/ci/`, `policies/kubernetes/allowed_addon_resources.rego`).
  - Runtime **Kyverno** policies (PSS baselines, tenant isolation, Policy Reporter UI) and Cosign/SLSA image verification.
- **Secrets Management:** External Secrets Operator (ESO) with 1Password SDK and GitHub App token generators on K3s; Docker secret rotation on Swarm.
- **Supply Chain Integrity:** Keyless Sigstore Cosign signing (`bin/ci/sign-release-blob.sh`), pinned GitHub Action SHAs, and upcoming SLSA v1.0 provenance attestations.

## Active & Planned Initiatives

1. **[Declarative OpenZiti Services](../1-projects/declarative-openziti-services.md)**
2. **[Floating Container Tags with SHA & SLSA Validation](../1-projects/floating-tags-slsa-validation.md)**
3. **[SLSA Attestation & Release Artifact Tracking Plan](../1-projects/slsa-release-attestation-plan.md)**
4. **[2027 Flux DevSecOps Platform](../1-projects/2027-flux-devsecops-platform.md)** (Project 1: Verified Everything)
