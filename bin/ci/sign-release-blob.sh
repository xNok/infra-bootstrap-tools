#!/usr/bin/env bash
set -euo pipefail

# Signs one or more release artifact files using keyless Cosign blob signing,
# producing a .sigstore.json verification bundle alongside each artifact.
# Usage: ./bin/ci/sign-release-blob.sh <file...>

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <file...>"
  exit 1
fi

signed_files=()

for file in "$@"; do
  if [[ "$file" == *.sigstore.json ]]; then
    continue
  fi
  if [[ ! -f "$file" ]]; then
    echo "Error: artifact file not found: $file" >&2
    exit 1
  fi

  bundle="${file}.sigstore.json"
  echo "Signing $file -> $bundle"
  cosign sign-blob --yes --bundle "$bundle" "$file"
  signed_files+=("$bundle")
done

if [[ -n "${GITHUB_STEP_SUMMARY:-}" && ${#signed_files[@]} -gt 0 ]]; then
  {
    echo "### :closed_lock_with_key: Release Artifacts Signed"
    for bundle in "${signed_files[@]}"; do
      echo "- \`$bundle\`"
    done
  } >> "$GITHUB_STEP_SUMMARY"
fi
