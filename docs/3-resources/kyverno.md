---
type: resource
description: Kubernetes-native policy engine for admission guardrails, Cosign/SLSA image verification, and Policy Reporter UI on OpenZiti.
related_projects:
  - 2027-flux-devsecops-platform
  - floating-tags-slsa-validation
related_areas:
  - security-identity
---

# Kyverno & Policy Reporter

## Overview

**Kyverno** serves as the Kubernetes-native policy engine in the Dark K3s stack, paired with **Policy Reporter** (exposed exclusively on the OpenZiti overlay at `http://kyverno.ziti`) to provide a visual compliance dashboard without exposing public ports.

---

## 1. Component Packaging (`kubernetes/infra-addons/components/kyverno`)

- **Self-contained repository:** `helm-repo.yaml` lives inside the component (`https://kyverno.github.io/kyverno/`) so clusters omitting Kyverno do not pull unused `HelmRepository` CRs.
- **Three coordinated `HelmRelease`s:**
  1. `kyverno` (`kyverno/kyverno`) — Core admission/background controller (1 replica baseline for homelabs & CI runners).
  2. `kyverno-policies` (`kyverno/kyverno-policies`, `dependsOn: kyverno`) — Standard Pod Security Standards (PSS) baseline rules.
  3. `policy-reporter` (`policy-reporter` with `releaseName: policy-reporter`, `ui.enabled: true`, `plugin.kyverno.enabled: true`, `dependsOn: kyverno`) — Exposes `policy-reporter-ui.kyverno.svc.cluster.local:8080`.
- **Two-layer values:** Uses `default-kyverno-values` / `default-kyverno-policies-values` / `default-policy-reporter-values` overridden by optional `${CLUSTER_NAME}-*-values` ConfigMaps with `reconcile.fluxcd.io/watch: Enabled`.

---

## 2. Rollout & Policy Lessons Learned

- **Safe `Audit` default in shared component:** `default-kyverno-policies.values.yaml` sets `validationFailureAction: Audit` so new clusters surface policy violations in Policy Reporter without unexpectedly breaking bootstrap or legacy workloads. Tighter enforcement (e.g., tenant PSS `baseline` enforcement) is layered intentionally via cluster/tenant settings.
- **Dark UI exposure via OpenZiti (`kyverno.ziti:80`):**
  - A Flux-managed Job (`ziti-expose-kyverno-ui`) runs `scripts/expose-kyverno-ui.sh` with `$$`-escaped shell variables (required under Flux `postBuild.substituteFrom`).
  - The script waits for both the OpenZiti controller API and the asynchronous `ziti-router` identity before creating `kyverno-ui` configs (`kyverno.ziti:80` → `policy-reporter-ui.kyverno.svc.cluster.local:8080`) and bind/dial policies (`@ziti-router` and `#kyverno-ui-clients`).
- **Predictable `releaseName`:** Setting `spec.releaseName: policy-reporter` ensures the backend Service name stays deterministic (`policy-reporter-ui`) for OpenZiti host configs.

---

## 3. Modern CEL Admission & Supply Chain Roadmap (2027)

- **CEL `ValidatingPolicy` (`policies.kyverno.io/v1`):** Replaces deprecated `ClusterPolicy` (`kyverno.io/v1`). Used in `kubernetes/apps/tenants/policies/` (`tenant-workload-isolation`, `require-tenant-applier-service-account`) to deny arbitrary long-running workloads in `tenant-*` namespaces and enforce Flux `ServiceAccount` impersonation.
- **Pre-merge CI Guardrails (Conftest/OPA):** Policies in `policies/` validate GitHub Actions workflows (`policies/ci/`) and enforce `kubernetes/infra-addons/` resource boundaries (`allowed_addon_resources.rego`) before changes merge.
- **Runtime Supply Chain (Kyverno + Cosign/SLSA):** Target engine for **Cosign + SLSA provenance verification** (`floating-tags-slsa-validation`), mutating verified floating tags to immutable `@sha256:...` digests.
