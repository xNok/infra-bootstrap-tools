---
type: resource
description: Kubernetes-native coding agent runtime (xNok/kubeopencode fork), multi-tenant Flux ResourceSet isolation, and dark OpenZiti UI.
related_projects:
  - 2027-flux-devsecops-platform
  - floating-tags-slsa-validation
related_areas:
  - ai-workflow-automation
  - developer-experience
---

# KubeOpenCode

## Overview

**KubeOpenCode** (`xNok/kubeopencode` fork) is our Kubernetes-native autonomous coding agent platform built on OpenCode. It supersedes earlier standalone `n8n` and Python (`agentic/` Prefect + Pydantic AI) prototypes as well as the experimental `palette-agent` deployment, unifying declarative Kubernetes CRDs (`Agent`, `Task`, `CronTask`, `AgentTemplate`, `Registry`) with a private operational web UI (`http://opencode.ziti`).

---

## 1. Fork & Runtime Stack (`xNok/kubeopencode`)

- **Chart & Images:** Deployed from `oci://ghcr.io/xnok/helm-charts` (`0.2.0`) with explicit overrides to `ghcr.io/xnok/kubeopencode:latest` (restores `/session/status` readiness probe and `--server` / `--attach` handling for OpenCode 2.x).
- **Agent Images:** `ghcr.io/xnok/kubeopencode-agent-{opencode,devbox,attach}:latest` bundle OpenCode `2.3.2` and **`rtk`** for condensed CLI token output.
- **CPU Compatibility Gotcha:** OpenCode 2.x `amd64` binaries require AVX2 by default; older nodes hitting `SIGILL` (exit `132`) need the `OPENCODE_VARIANT=baseline` build.

---

## 2. Controller vs. Tenant Workload Separation

1. **Application, Not Infra-Addon:** KubeOpenCode lives in `kubernetes/apps/` and `kubernetes/fleet/<cluster>/apps/`, never in `kubernetes/infra-addons/`.
2. **Two-Plane Lifecycle:**
   - **Controller Plane (`kubeopencode-system`):** Deploys CRDs, operator, and UI server (`ClusterIP` on port `2746`, exposed privately via OpenZiti `opencode.ziti`).
   - **Tenant Plane (`tenant-<repo>`):** Child Flux `Kustomization`s declare `dependsOn: [kubeopencode-controller]` so CRDs exist before `Agent`/`Task` manifests reconcile.

---

## 3. Sovereign Tenant Isolation (`ResourceSet` Factory + Kyverno CEL)

Rather than duplicating enrollment YAML per repo, a cluster-root **Flux Operator `ResourceSet`** (`kubernetes/fleet/k3s/apps/tenants.yaml`) stamps out each tenant's security envelope from ~5 input lines:
- **Namespace & PSS:** `tenant-<name>` with Pod Security Standards (`baseline` / `restricted`).
- **Impersonated Flux Applier:** Child `Kustomization` runs with `spec.serviceAccountName: tenant-<name>-applier` and `spec.targetNamespace: tenant-<name>`, restricted strictly to `kubeopencode.io/*` (`agents`, `agenttemplates`, `crontasks`, `registries`, `tasks`) and `configmaps` — never `cluster-admin`.
- **Staged GC Advantage:** `ResourceSet` deletes child Flux `Kustomization`s and waits for finalizers *before* removing the impersonated `ServiceAccount` and `Namespace`, preventing stuck `Terminating` namespaces.
- **Defense-in-Depth Admission:** Kyverno CEL `ValidatingPolicy` (`policies.kyverno.io/v1`) blocks `Deployment`/`StatefulSet`/`DaemonSet` workloads inside `tenant-*` namespaces and requires `tenant-*-applier` impersonation.
- **Credentials & Egress:** ESO `GithubAccessToken` generator mints short-lived 1-hour GitHub App tokens alongside 1Password-synced LLM keys (`opencode-go`, Google GenAI), paired with egress `NetworkPolicy` blocking private RFC1918/metadata CIDRs.

---

## 4. Key Architectural Takeaways for 2027

- **Dual Lifecycle ("Whole Agent" Pattern):** Prompts, skills, and `AGENTS.md` evolve rapidly via Git hot-reload inside `.kubeopencode/`, while controller/CRD infrastructure upgrades slowly via GitOps.
- **The `ResourceSet` Homogeneity Trap:** `ResourceSet` shines for uniform tenant envelopes and catalog installs, whereas heterogeneous satellite stacks (e.g., full Prometheus/SRE bundles) shouldn't be crammed into mega-templates.
- **Escape Gate (`ArtifactGenerator` → `ExternalArtifact`):** Flux `ArtifactGenerator` (`source.extensions.fluxcd.io/v1beta1`) can compose an upstream repo's `.kubeopencode/` with central platform credential patches in-cluster without extra per-tenant overlay files.
- **Supply Chain Target:** Key testbed for [`floating-tags-slsa-validation`](../1-projects/floating-tags-slsa-validation.md) so `:latest` agent tags verify Cosign/SLSA provenance before execution.
