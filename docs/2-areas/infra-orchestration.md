---
type: area
description: Dual-track container orchestration and Day-0/Day-1 bootstrapping across Dark K3s (Flux OCI flagship) and Docker Swarm (pragmatic track).
related_projects:
  - 2027-flux-devsecops-platform
  - declarative-openziti-services
related_resources:
  - k3s
  - flux
  - caddy
  - portainer
  - openziti
  - kyverno
---

# Infrastructure Orchestration

## Overview

Infrastructure Orchestration is the ongoing responsibility for bootstrapping hosts and operating container platforms across two complementary tracks:
- **Dark K3s + Flux D2 GitOps (Flagship):** Security-first Kubernetes platform bootstrapped via Ansible (`k3s_os_hardening` → `k3s_server` → `k3s_flux_bootstrap`) and managed via Flux Operator OCI artifacts (`kubernetes/infra-addons/` & `kubernetes/fleet/`).
- **Docker Swarm (Pragmatic Track):** Low-overhead, single-binary orchestration (`docker`, `docker_swarm_*`, Caddy, Portainer, Rclone) maintained for minimalist homelabs and low-spec nodes.

## Scope

- **Day-0 Host & Cluster Bootstrap (`ansible/`):** Maintaining the `xnok.infra_bootstrap_tools` Ansible Collection (Terraform/cloud provisioning, UFW/OS hardening, Docker Swarm, K3s, and Flux bootstrap).
- **Day-1 Managed Add-ons (`kubernetes/infra-addons/`):** Curating OPA-guarded, Cosign-signed Kustomize Components (`cert-manager`, `trust-manager`, `kyverno`, `openziti`, `external-secrets`, etc.) reconciled via Flux Operator.
- **Ingress & Perimeter:** Caddy with automated TLS on Swarm; zero-public-port OpenZiti mesh and `external-dns` on Dark K3s.
- **Operational UI & Verification:** Portainer on Swarm; Flux Operator UI / Policy Reporter / KubeOpenCode over OpenZiti on K3s, with ephemeral Kind + local OCI registry tests (`make k3s-test`).

## Active & Planned Initiatives

1. **[2027 Flux DevSecOps Platform](../1-projects/2027-flux-devsecops-platform.md)** — Evolving `infra-addons` into a Flux-native marketplace (`ResourceSet`, `ExternalArtifact`, `tofu-controller`).
2. **[Declarative OpenZiti Services](../1-projects/declarative-openziti-services.md)** — Managing overlay entities declaratively in GitOps alongside cluster workloads.
