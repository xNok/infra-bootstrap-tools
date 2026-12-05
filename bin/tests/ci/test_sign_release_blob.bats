#!/usr/bin/env bats

setup() {
  export TEST_TEMP_DIR="$(mktemp -d)"
  export SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." >/dev/null 2>&1 && pwd)"
  export SCRIPT="$SCRIPT_DIR/ci/sign-release-blob.sh"

  mkdir -p "$TEST_TEMP_DIR/bin" "$TEST_TEMP_DIR/dist"
  cat << MOCK > "$TEST_TEMP_DIR/bin/cosign"
#!/usr/bin/env bash
echo "cosign \$*" >> "$TEST_TEMP_DIR/cosign_calls.log"
MOCK
  chmod +x "$TEST_TEMP_DIR/bin/cosign"

  touch "$TEST_TEMP_DIR/dist/app-0.1.0.whl"
  touch "$TEST_TEMP_DIR/dist/app-0.1.0.tar.gz"
  touch "$TEST_TEMP_DIR/dist/existing.sigstore.json"

  export PATH="$TEST_TEMP_DIR/bin:$PATH"
  export GITHUB_STEP_SUMMARY="$TEST_TEMP_DIR/step_summary.md"
}

teardown() {
  rm -rf "$TEST_TEMP_DIR"
}

@test "sign-release-blob.sh fails with no arguments" {
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "sign-release-blob.sh signs artifacts and skips sigstore bundles" {
  run "$SCRIPT" "$TEST_TEMP_DIR/dist/"*
  [ "$status" -eq 0 ]

  run cat "$TEST_TEMP_DIR/cosign_calls.log"
  [ "${#lines[@]}" -eq 2 ]
  [[ "${lines[0]}" == "cosign sign-blob --yes --bundle $TEST_TEMP_DIR/dist/app-0.1.0.tar.gz.sigstore.json $TEST_TEMP_DIR/dist/app-0.1.0.tar.gz" ]]
  [[ "${lines[1]}" == "cosign sign-blob --yes --bundle $TEST_TEMP_DIR/dist/app-0.1.0.whl.sigstore.json $TEST_TEMP_DIR/dist/app-0.1.0.whl" ]]

  run cat "$GITHUB_STEP_SUMMARY"
  [[ "$output" == *"### :closed_lock_with_key: Release Artifacts Signed"* ]]
  [[ "$output" == *"app-0.1.0.tar.gz.sigstore.json"* ]]
  [[ "$output" == *"app-0.1.0.whl.sigstore.json"* ]]
}
