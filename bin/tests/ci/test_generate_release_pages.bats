#!/usr/bin/env bats

setup() {
  export MOCK_REPO="$(mktemp -d)"

  mkdir -p "$MOCK_REPO/ansible/roles/demo_role"
  mkdir -p "$MOCK_REPO/kubernetes/apps"
  mkdir -p "$MOCK_REPO/stacks/demo_stack"
  mkdir -p "$MOCK_REPO/agentic"
  mkdir -p "$MOCK_REPO/terraform/demo_tf"
  mkdir -p "$MOCK_REPO/.boilerplates"

  cat << 'EOF' > "$MOCK_REPO/ansible/package.json"
{"name": "ansible-collection-infra-bootstrap-tools", "version": "1.2.3"}
EOF
  cat << 'EOF' > "$MOCK_REPO/ansible/CHANGELOG.md"
# ansible-collection-infra-bootstrap-tools

## 1.2.3

### Patch Changes

- Fix demo role
EOF
  cat << 'EOF' > "$MOCK_REPO/ansible/roles/demo_role/package.json"
{"name": "ansible-role-demo", "version": "0.1.0"}
EOF
  cat << 'EOF' > "$MOCK_REPO/kubernetes/package.json"
{"name": "infra-bootstrap-tools-kubernetes", "version": "0.1.0"}
EOF
  cat << 'EOF' > "$MOCK_REPO/kubernetes/apps/package.json"
{"name": "kubernetes-apps", "version": "0.3.0"}
EOF
  cat << 'EOF' > "$MOCK_REPO/stacks/package.json"
{"name": "infra-bootstrap-tools-stacks", "version": "1.0.4"}
EOF
  cat << 'EOF' > "$MOCK_REPO/stacks/demo_stack/package.json"
{"name": "docker-stack-demo", "version": "0.0.1"}
EOF
  cat << 'EOF' > "$MOCK_REPO/agentic/package.json"
{"name": "infra-bootstrap-tools-agentic", "version": "0.1.2"}
EOF
  cat << 'EOF' > "$MOCK_REPO/terraform/package.json"
{"name": "infra-bootstrap-tools-terraform", "version": "0.1.0"}
EOF
  cat << 'EOF' > "$MOCK_REPO/terraform/demo_tf/package.json"
{"name": "terraform-demo", "version": "0.1.0"}
EOF
  cat << 'EOF' > "$MOCK_REPO/.boilerplates/package.json"
{"name": "infra-bootstrap-tools-boilerplates", "version": "0.1.0"}
EOF
}

teardown() {
  rm -rf "$MOCK_REPO"
}

@test "generate-release-pages.sh creates overview and all domain pages" {
  run ./bin/ci/generate-release-pages.sh "$MOCK_REPO"
  [ "$status" -eq 0 ]

  local out="$MOCK_REPO/website/content/en/docs/releases"
  [ -f "$out/overview.md" ]
  [ -f "$out/ansible.md" ]
  [ -f "$out/kubernetes.md" ]
  [ -f "$out/stacks.md" ]
  [ -f "$out/agentic.md" ]
  [ -f "$out/terraform.md" ]
  [ -f "$out/boilerplates.md" ]

  run cat "$out/overview.md"
  [[ "$output" == *"ansible-collection-infra-bootstrap-tools"* ]]
  [[ "$output" == *"\`1.2.3\`"* ]]

  run cat "$out/ansible.md"
  [[ "$output" == *"ansible-role-demo"* ]]
  [[ "$output" == *"Fix demo role"* ]]

  run cat "$out/terraform.md"
  [[ "$output" == *"No releases published yet"* ]]
}
