---
type: project
status: active
description: Upgrade KubeOpenCode controller, server, and agent templates from upstream v0.1.9 to the xNok/kubeopencode fork supporting OpenCode 2.x and bundled rtk.
related_projects:
  - install-kubeopencode-k3s
  - github-app-agent-integration
related_areas:
  - infra-orchestration
  - ai-workflow-automation
---

# Upgrade KubeOpenCode to the `xNok/kubeopencode` Fork

## 1. Overview & Upgrade Scope

This project upgrades the cluster's KubeOpenCode deployment from the upstream `kubeopencode/kubeopencode` `v0.1.9` release to the maintained `xNok/kubeopencode` fork (`0.2.0` Helm chart + `ghcr.io/xnok/*` images):

| Component | Before (Upstream) | After (`xNok/kubeopencode` Fork) |
| :--- | :--- | :--- |
| **HelmRepository** | `oci://ghcr.io/kubeopencode/helm-charts` | `oci://ghcr.io/xnok/helm-charts` |
| **Helm Chart Version** | `0.1.9` | `0.2.0` |
| **Controller & Server Image** | `ghcr.io/kubeopencode/kubeopencode` (chart default) | `ghcr.io/xnok/kubeopencode:latest` (`pullPolicy: Always`) |
| **Agent OpenCode Image** | `ghcr.io/kubeopencode/kubeopencode-agent-opencode:latest` / `quay.io/...` | `ghcr.io/xnok/kubeopencode-agent-opencode:latest` (OpenCode 2.3.2 + `rtk`) |
| **Agent Devbox Image** | `ghcr.io/kubeopencode/kubeopencode-agent-devbox:latest` / `quay.io/...` | `ghcr.io/xnok/kubeopencode-agent-devbox:latest` (with bundled `rtk`) |
| **Agent Attach Image** | `ghcr.io/kubeopencode/kubeopencode-agent-attach:latest` | `ghcr.io/xnok/kubeopencode-agent-attach:latest` |

## 2. Key Technical Decisions

### Explicit Controller & Server Image Overrides
In `xNok/kubeopencode` chart `0.2.0`, `charts/kubeopencode/values.yaml` still sets `controller.image.repository` and `server.image.repository` to `ghcr.io/kubeopencode/kubeopencode` by default. Both must be explicitly overridden in [helm-release.yaml](../../kubernetes/apps/kubeopencode/helm-release.yaml) so the deployment pulls from `ghcr.io/xnok/kubeopencode`.

### Tracking `latest` (`pullPolicy: Always`) for Controller & Server
The `v0.2.0` tag on `xNok/kubeopencode` predates commit `d727ef4` (`fix(controller): restore /session/status probe and support --server in attach command`), which:
- Restores `/session/status` as the readiness probe path (compatible with both OpenCode 1.x and 2.x).
- Adds runtime `--server` vs `--attach` detection in `pod_builder.go` for OpenCode 2.x attach sessions.

Because `ghcr.io/xnok/kubeopencode:latest` includes `d727ef4` (and `kubeopencodeConfig.create: true` with an empty `systemImage.image` inherits the controller image), `helm-release.yaml` tracks `tag: "latest"` with `pullPolicy: Always` until `v0.2.1` is tagged.

### Agent Images with OpenCode 2.x and `rtk`
Both `.kubeopencode/agent-template.yaml` and the preserved `kubernetes/apps/kubeopencode-agents/palette-agent/agent-template.yaml` catalogue blueprint are updated to `ghcr.io/xnok/kubeopencode-agent-{opencode,devbox,attach}:latest`, which bundle OpenCode `2.3.2` and `rtk` (token-reducing CLI wrapper).

## 3. Operational Notes

- **Dual-Version Compatibility**: KubeOpenCode `v0.2.0+` supports OpenCode 1.x and 2.x agents side-by-side in the same cluster. External tenant repositories (such as `cncf-landscape-a-to-z`) can upgrade their `.kubeopencode/agent-template.yaml` images independently without breakage.
- **No CRD Changes in `v0.2.0`**: The `v0.2.0` release introduces no CRD schema changes relative to `v0.1.9`, and `HelmRelease` already specifies `crds: CreateReplace` for both `install` and `upgrade`.
- **AVX2 CPU Requirement**: Upstream OpenCode 2.x `amd64` binaries use AVX2 instructions by default. If any K3s node lacks AVX2 and agent pods fail with `SIGILL` (exit code 132), build/use the `OPENCODE_VARIANT=baseline` variant of `kubeopencode-agent-opencode`.
- **GitOps Delivery**: Changes are deployed via Flux (`oci://ghcr.io/xnok/manifests/kubernetes/apps:latest` published via changesets for `kubernetes-apps`), not applied manually to `k3s-ziti`.
