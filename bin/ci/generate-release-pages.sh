#!/usr/bin/env bash
set -euo pipefail

# Generates Hugo release and changelog pages per domain from package.json and CHANGELOG.md files.
# Usage: ./bin/ci/generate-release-pages.sh [repo_root]

REPO_ROOT="${1:-$(pwd)}"
OUT_DIR="$REPO_ROOT/website/content/en/docs/releases"

mkdir -p "$OUT_DIR"

read_json_field() {
  local file="$1"
  local field="$2"
  if command -v yq >/dev/null 2>&1; then
    yq -r ".${field} // \"\"" "$file"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1], encoding="utf-8")).get(sys.argv[2], ""))' "$file" "$field"
  elif command -v node >/dev/null 2>&1; then
    node -e 'const d = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")); console.log(d[process.argv[2]] || "");' "$file" "$field"
  else
    echo "Error: yq, python3, or node is required to parse JSON" >&2
    exit 1
  fi
}

format_changelog() {
  local changelog_file="$1"
  local heading_shift="${2:-1}"
  awk -v shift="$heading_shift" '
    NR == 1 && /^# / { next }
    /^#+ / {
      match($0, /^#+/)
      hashes = substr($0, 1, RLENGTH)
      rest = substr($0, RLENGTH + 1)
      prefix = hashes
      for (i = 0; i < shift; i++) prefix = prefix "#"
      print prefix rest
      next
    }
    { print }
  ' "$changelog_file"
}

write_domain_page() {
  local slug="$1"
  local title="$2"
  local description="$3"
  local tag_pattern="$4"
  local publish_target="$5"
  local signing_note="$6"
  local domain_dir="$7"
  local child_glob="$8"

  local parent_pkg="$REPO_ROOT/$domain_dir/package.json"
  local parent_name
  local parent_version
  parent_name=$(read_json_field "$parent_pkg" "name")
  parent_version=$(read_json_field "$parent_pkg" "version")

  local out_file="$OUT_DIR/${slug}.md"

  {
    cat <<EOF
---
title: "${title}"
slug: ${slug}
description: "${description}"
tags:
  - releases
  - changelog
  - ${slug}
---

> **Package:** \`${parent_name}\` · **Current Version:** \`${parent_version}\` · **Tag Format:** \`${tag_pattern}\`

| Property | Value |
| :--- | :--- |
| **Package Name** | \`${parent_name}\` |
| **Current Version** | \`${parent_version}\` |
| **Publish Target** | ${publish_target} |
| **Release Signing** | ${signing_note} |

EOF

    if [[ -n "$child_glob" ]]; then
      local child_pkgs=()
      shopt -s nullglob
      for p in "$REPO_ROOT"/$child_glob; do
        [[ -f "$p" ]] && child_pkgs+=("$p")
      done
      shopt -u nullglob

      if [[ ${#child_pkgs[@]} -gt 0 ]]; then
        echo "## Component Versions"
        echo ""
        echo "| Component | Version | Changelog |"
        echo "| :--- | :--- | :--- |"
        for p in "${child_pkgs[@]}"; do
          local cname cver cdir has_cl
          cname=$(read_json_field "$p" "name")
          cver=$(read_json_field "$p" "version")
          cdir=$(dirname "$p")
          if [[ -f "$cdir/CHANGELOG.md" ]]; then
            has_cl="Available below"
          else
            has_cl="No entries yet"
          fi
          echo "| \`${cname}\` | \`${cver}\` | ${has_cl} |"
        done
        echo ""
      fi
    fi

    echo "## Changelog"
    echo ""
    local parent_cl="$REPO_ROOT/$domain_dir/CHANGELOG.md"
    if [[ -f "$parent_cl" ]]; then
      format_changelog "$parent_cl" 1
    else
      echo "_No releases published yet (initial tracked version \`${parent_version}\`)._"
    fi
    echo ""

    if [[ -n "$child_glob" ]]; then
      local child_pkgs=()
      shopt -s nullglob
      for p in "$REPO_ROOT"/$child_glob; do
        [[ -f "$p" ]] && child_pkgs+=("$p")
      done
      shopt -u nullglob

      local has_child_changelogs=0
      for p in "${child_pkgs[@]}"; do
        local cdir
        cdir=$(dirname "$p")
        if [[ -f "$cdir/CHANGELOG.md" ]]; then
          has_child_changelogs=1
          break
        fi
      done

      if [[ $has_child_changelogs -eq 1 ]]; then
        echo "## Component Changelogs"
        echo ""
        for p in "${child_pkgs[@]}"; do
          local cname cver cdir
          cname=$(read_json_field "$p" "name")
          cver=$(read_json_field "$p" "version")
          cdir=$(dirname "$p")
          if [[ -f "$cdir/CHANGELOG.md" ]]; then
            echo "<details>"
            echo "<summary><code>${cname}@${cver}</code></summary>"
            echo ""
            format_changelog "$cdir/CHANGELOG.md" 2
            echo ""
            echo "</details>"
            echo ""
          fi
        done
      fi
    fi
  } > "$out_file"
}

count_children() {
  local child_glob="$1"
  if [[ -z "$child_glob" ]]; then
    echo "0"
    return
  fi
  local count=0
  shopt -s nullglob
  for p in "$REPO_ROOT"/$child_glob; do
    [[ -f "$p" ]] && count=$((count + 1))
  done
  shopt -u nullglob
  echo "$count"
}

write_overview_page() {
  local out_file="$OUT_DIR/overview.md"
  local ansible_ver k8s_ver stacks_ver agentic_ver terraform_ver boilerplates_ver
  ansible_ver=$(read_json_field "$REPO_ROOT/ansible/package.json" "version")
  k8s_ver=$(read_json_field "$REPO_ROOT/kubernetes/package.json" "version")
  stacks_ver=$(read_json_field "$REPO_ROOT/stacks/package.json" "version")
  agentic_ver=$(read_json_field "$REPO_ROOT/agentic/package.json" "version")
  terraform_ver=$(read_json_field "$REPO_ROOT/terraform/package.json" "version")
  boilerplates_ver=$(read_json_field "$REPO_ROOT/.boilerplates/package.json" "version")

  local ansible_cnt k8s_cnt stacks_cnt terraform_cnt
  ansible_cnt=$(count_children "ansible/roles/*/package.json")
  k8s_cnt=$(count_children "kubernetes/*/package.json")
  stacks_cnt=$(count_children "stacks/*/package.json")
  terraform_cnt=$(count_children "terraform/*/package.json")

  cat > "$out_file" <<EOF
---
title: "Releases & Changelogs"
slug: overview
description: "Per-domain release versions, changelogs, and Cosign signature verification for infra-bootstrap-tools."
tags:
  - releases
  - changelog
  - changesets
  - cosign
---

\`infra-bootstrap-tools\` uses **per-domain hierarchical versioning** managed by [Changesets]({{< relref "../tools/changesets.md" >}}). Each domain is versioned independently, and updates to child packages cascade a patch bump to their parent domain.

## Domain Release Matrix

| Domain | Parent Package | Version | Sub-packages | Publish Target | Cosign Signing | Changelog |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Ansible Collection** | \`ansible-collection-infra-bootstrap-tools\` | \`${ansible_ver}\` | ${ansible_cnt} | Ansible Galaxy + GitHub Releases | Keyless blob (\`.sigstore.json\`) | [View]({{< relref "./ansible.md" >}}) |
| **Kubernetes & GitOps** | \`infra-bootstrap-tools-kubernetes\` | \`${k8s_ver}\` | ${k8s_cnt} | GHCR Flux OCI (\`ghcr.io/xnok/manifests/kubernetes/*\`) | Keyless OCI signature | [View]({{< relref "./kubernetes.md" >}}) |
| **Docker Stacks** | \`infra-bootstrap-tools-stacks\` | \`${stacks_ver}\` | ${stacks_cnt} | GitHub Releases (\`.zip\` bundles) | Keyless blob (\`.sigstore.json\`) | [View]({{< relref "./stacks.md" >}}) |
| **Agentic Automation** | \`infra-bootstrap-tools-agentic\` | \`${agentic_ver}\` | 0 | GitHub Releases (wheel + sdist) | Keyless blob (\`.sigstore.json\`) | [View]({{< relref "./agentic.md" >}}) |
| **Terraform Modules** | \`infra-bootstrap-tools-terraform\` | \`${terraform_ver}\` | ${terraform_cnt} | Git Tags & Changelogs | Git tag history | [View]({{< relref "./terraform.md" >}}) |
| **Boilerplates** | \`infra-bootstrap-tools-boilerplates\` | \`${boilerplates_ver}\` | 0 | Git Tags (Remote Templates \`?ref=\`) | Git tag history | [View]({{< relref "./boilerplates.md" >}}) |

## Verifying Release Signatures

Release archives and OCI artifacts are signed in GitHub Actions via Sigstore **Cosign** keyless OIDC signing:

\`\`\`bash
# Verify a GitHub Release archive (.tar.gz, .whl, .zip) using its .sigstore.json bundle
cosign verify-blob \\
  --bundle <artifact>.sigstore.json \\
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \\
  --certificate-identity-regexp "^https://github.com/xNok/infra-bootstrap-tools/" \\
  <artifact>

# Verify an OCI container image or Kubernetes Flux OCI artifact
cosign verify \\
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \\
  --certificate-identity-regexp "^https://github.com/xNok/infra-bootstrap-tools/" \\
  ghcr.io/xnok/<image-or-manifest>@sha256:<digest>
\`\`\`
EOF
}

write_domain_page \
  "ansible" \
  "Ansible Collection Releases" \
  "Release history and role changelogs for ansible-collection-infra-bootstrap-tools." \
  "ansible-collection-infra-bootstrap-tools@<version>" \
  "Ansible Galaxy (\`xnok.infra_bootstrap_tools\`) & GitHub Releases (\`.tar.gz\`)" \
  "Cosign keyless blob signature (\`.tar.gz.sigstore.json\`)" \
  "ansible" \
  "ansible/roles/*/package.json"

write_domain_page \
  "kubernetes" \
  "Kubernetes & GitOps Releases" \
  "Release history for kubernetes-apps, kubernetes-fleet, and kubernetes-infra-addons." \
  "kubernetes-*@<version>" \
  "GHCR Flux OCI Artifacts (\`oci://ghcr.io/xnok/manifests/kubernetes/*\`)" \
  "Cosign keyless OCI signature" \
  "kubernetes" \
  "kubernetes/*/package.json"

write_domain_page \
  "stacks" \
  "Docker Stacks Releases" \
  "Release history for Docker Compose stacks (n8n, openziti, prefect)." \
  "infra-bootstrap-tools-stacks@<version>" \
  "GitHub Releases (individual and bundled \`.zip\` archives)" \
  "Cosign keyless blob signature (\`.zip.sigstore.json\`)" \
  "stacks" \
  "stacks/*/package.json"

write_domain_page \
  "agentic" \
  "Agentic Python Releases" \
  "Release history for the infra-bootstrap-tools-agentic Python package." \
  "infra-bootstrap-tools-agentic@<version>" \
  "GitHub Releases (\`.whl\` and \`.tar.gz\` sdist)" \
  "Cosign keyless blob signature (\`.sigstore.json\`)" \
  "agentic" \
  ""

write_domain_page \
  "terraform" \
  "Terraform Modules Releases" \
  "Version tracking and changelogs for Terraform provisioning modules." \
  "infra-bootstrap-tools-terraform@<version>" \
  "Git Tags & Changelogs" \
  "Git tag history" \
  "terraform" \
  "terraform/*/package.json"

write_domain_page \
  "boilerplates" \
  "Boilerplates Releases" \
  "Version tracking for Gruntwork Boilerplate remote templates." \
  "infra-bootstrap-tools-boilerplates@<version>" \
  "Git Tags (Gruntwork Remote Templates \`?ref=\`)" \
  "Git tag history" \
  ".boilerplates" \
  ""

write_overview_page

echo "Generated release pages in $OUT_DIR"
