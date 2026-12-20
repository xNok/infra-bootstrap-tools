---
type: resource
description: Gruntwork Boilerplate version-pinned remote templates for scaffolding Ansible roles, stacks, fleets, and addons.
related_projects:
  - 2027-flux-devsecops-platform
related_areas:
  - developer-experience
  - infra-orchestration
---

# Gruntwork Boilerplate

## Overview

[Gruntwork Boilerplate](https://github.com/gruntwork-io/boilerplate) provides declarative, version-pinned project and component scaffolding in `.boilerplates/`, replacing ad-hoc bash generators (`ibt`).

## Current Usage

- **Versioned Remote Templates:** Tracked via Changesets (`infra-bootstrap-tools-boilerplates@*`), allowing external repos to pin specific template versions using Boilerplate's remote URL syntax (`github.com/xNok/infra-bootstrap-tools//.boilerplates/<template>?ref=...`).
- **Existing Templates (`.boilerplates/README.md`):**
  - `ansible-role`: Standard Ansible role skeleton (`assets/`, `defaults/`, `meta/`, `tasks/`, `package.json`).
  - `stack`: Docker Swarm / Compose stack skeleton (`README.md`, `<Name>.local.yaml`, `package.json`).

## 2027 Direction

- Expand `.boilerplates/` with **`infra-addon`** (to scaffold OPA-compliant `kubernetes/infra-addons/` components for contributors) and **`k3s-fleet`** (for external users bootstrapping a Dark K3s + Flux OCI cluster).
- Pair with **Agent Skills** (`SKILL.md`) so humans and coding agents share the exact same deterministic scaffolding entrypoints.
