---
type: resource
description: Dark K3s control-plane architecture, Ansible Day-0 bootstrap pipeline, host hardening, DNS/LoadBalancer strategy, and Kind parity.
related_projects:
  - 2027-flux-devsecops-platform
related_areas:
  - infra-orchestration
  - security-identity
---

# K3s (Dark K3s & Day-0 Bootstrap)

## Overview

In `infra-bootstrap-tools`, **K3s** powers the security-first flagship orchestration track (**Dark K3s**). Rather than replacing Docker Swarm everywhere, K3s is chosen specifically where Kubernetes operators unlock capabilities Swarm lacks: automated mTLS (`cert-manager` + `trust-manager`), admission policy enforcement (`kyverno`), external secret synchronization (`external-secrets`), and zero-trust overlay ingress (`openziti`).

Docker Swarm remains a supported pragmatic Day-0 track in `xnok.infra_bootstrap_tools` for low-spec or minimalist homelab setups.

---

## 1. Dark Control-Plane Architecture

A Dark K3s node exposes **zero public Kubernetes API ports** (`6443` is never reachable from the internet):

```yaml
# /etc/rancher/k3s/config.yaml (managed by ansible/roles/k3s_server)
write-kubeconfig-mode: "600"
bind-address: "127.0.0.1"
tls-san:
  - "k3s.ziti"
disable:
  - "traefik"
```

- **`bind-address: 127.0.0.1`:** K3s listens strictly on loopback; public/private cloud NICs never accept port `6443`.
- **`tls-san: k3s.ziti`:** Matches the OpenZiti intercept hostname so `kubectl` / `kubeztl` passes TLS verification cleanly over the overlay mesh.
- **Config file over systemd flags:** Moving flags into `/etc/rancher/k3s/config.yaml` allows clean Ansible reconfiguration (legacy CLI args in `k3s.service` trigger a one-time reinstall migration).

---

## 2. Ansible Day-0 Bootstrap Pipeline

Ansible (`xnok.infra_bootstrap_tools`) remains the critical Day-0 machine-to-cluster handoff:

1. **`k3s_os_hardening`:** Configures UFW default-deny incoming (`6443` blocked publicly; only OpenZiti ports `1280` / `8442` and temporary SSH allowed, with SSH Zitification as the final lockdown).
2. **`k3s_server`:** Installs K3s with `/etc/rancher/k3s/config.yaml` and `k3s_server_use_openziti_dark` toggle (`127.0.0.1` vs `0.0.0.0`).
3. **`k3s_flux_bootstrap`:** Injects minimal bootstrap secrets from 1Password (`flux-system` GHCR pull secret, `onepassword-service-account`, `cluster-env` ConfigMap) and installs the **Flux Operator** pointing at the fleet OCI artifact (`path: "."`).

### Operational Gotchas Learned
- **Collection build cache:** Playbooks reference FQCNs (`xnok.infra_bootstrap_tools.*`); run `make install-collection` after local role edits so `~/.ansible/collections` picks up changes.
- **1Password CLI on Linux:** Desktop app integration requires primary group `onepassword-cli` (`gid 30001`), runnable via `sg onepassword-cli`.

---

## 3. DNS & Bare-Metal Load Balancing Strategy

| Concern | Single-Node Baseline | Multi-Node / Burst Roadmap |
| :--- | :--- | :--- |
| **Load Balancing** | Embedded K3s **ServiceLB (Klipper)** binds host ports (`1280`, `8442`) with zero dependencies. | Disable Klipper (`--disable servicelb`) and adopt **MetalLB** (or **Kube-VIP** for HA `:6443` VIP, or **Cilium** L2/BGP). |
| **DNS Automation** | **ExternalDNS** (`v0.20.0+` for `EndpointSlices` compatibility) watches `Service`/`Node` and updates DigitalOcean `A` records (`ziti.nokwebspace.ovh`). | Multiple `A` records give native DNS round-robin across edge routers; OpenZiti SDKs automatically cycle to healthy routers. |
| **Role Split** | `cert-manager` handles X.509/ACME `TXT` challenges; `external-dns` handles `A`/`CNAME` records; Ansible only seeds the initial DO token secret. | Fleet stays 100% patch-free; `metallb` plugs in as an `infra-addons` component. |

---

## 4. Local Parity with Kind (`make k3s-test`)

Every K3s platform change is validated at **\$0/month** against an ephemeral **Kind** cluster + local OCI registry (`bin/tests/flux-d2/test.sh`):
- `fleet/kind` mirrors `fleet/k3s` structurally (using in-cluster Keycloak in Kind vs. Auth0 in production).
- Integration assertions verify Flux Operator, `infra-addons`, `cert-manager`, `trust-manager`, OpenZiti router enrollment, ESO secret sync, ExternalDNS, and Kyverno end-to-end.

## References

- [Kubernetes Overview Docs](../../website/content/en/docs/kubernetes/k1.overview.md)
- [K3s Ansible Bootstrap Docs](../../website/content/en/docs/kubernetes/k3.k3s_ansible.md)
- [Local Testing with Kind](../../website/content/en/docs/kubernetes/k7.local_testing_kind.md)
