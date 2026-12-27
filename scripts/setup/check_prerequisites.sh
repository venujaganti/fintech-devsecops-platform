#!/usr/bin/env bash
set -euo pipefail
missing=0
for tool in git python3 docker; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'OK  %-12s %s\n' "$tool" "$(command -v "$tool")"
  else
    printf 'MISSING %s\n' "$tool"
    missing=1
  fi
done
for tool in terraform kubectl helm trivy checkov conftest; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'OK  %-12s %s\n' "$tool" "$(command -v "$tool")"
  else
    printf 'OPTIONAL %s (needed for infrastructure/deployment workflows)\n' "$tool"
  fi
done
exit "$missing"
