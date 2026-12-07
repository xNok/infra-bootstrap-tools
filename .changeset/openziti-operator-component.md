---
"kubernetes-infra-addons": minor
---

Add `openziti-operator` Kustomize component (`alialjaffer/openziti-operator` v0.4.0) alongside the legacy `openziti-jobs` component, splitting `openziti` into a shared controller base and adding migration overlays for `k3s` cutover.
