---
type: area
description: Kubernetes-native coding agents (KubeOpenCode) and repo-scoped agentic automation on Dark K3s.
related_projects:
  - 2027-flux-devsecops-platform
  - floating-tags-slsa-validation
related_resources:
  - kubeopencode
  - flux
  - kyverno
---

# AI Workflow Automation

## Overview

AI Workflow Automation focuses on running autonomous coding and operational agents securely inside Kubernetes via **KubeOpenCode**, superseding earlier standalone Python (`agentic/` Prefect/Pydantic AI) and `n8n` experiments.

## Scope

- **Kubernetes-Native Agent Runtime:** Operating `xNok/kubeopencode` on Dark K3s with declarative `.kubeopencode/` templates, scheduled crontasks (e.g., docs audits), and private OpenZiti UI access (`opencode.ziti`).
- **Tenant Isolation & Identity:** Enforcing Pod Security Standards (`baseline`), scoped tenant RBAC (`registries.kubeopencode.io`), GitHub App token sync via External Secrets Operator, and multi-provider LLM credentials (`opencode-go`, Google GenAI).
- **Supply Chain Guardrails:** Using KubeOpenCode workloads as a real-world target for Kyverno + Cosign/SLSA verification of floating container tags.
- **Agent Skills (`SKILL.md`):** Packaging repeatable infra bootstrap and addon curation workflows as portable agent skills in the 2027 DevXP roadmap.

## Active & Planned Initiatives

1. **[Floating Container Tags with SHA & SLSA Validation](../1-projects/floating-tags-slsa-validation.md)**
2. **[2027 Flux DevSecOps Platform](../1-projects/2027-flux-devsecops-platform.md)**
