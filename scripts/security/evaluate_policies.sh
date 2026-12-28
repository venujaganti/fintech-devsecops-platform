#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

command -v conftest >/dev/null 2>&1 || {
  echo "conftest is required to evaluate Rego policies" >&2
  exit 127
}

# Validate policy syntax and evaluate Kubernetes manifests.
conftest verify --policy security/policies
conftest test --policy security/policies kubernetes/base kubernetes/overlays

# Terraform plan policy evaluation is optional until a plan is deliberately supplied.
# Never create or apply infrastructure from this script.
if [[ -n "${TFPLAN_JSON:-}" ]]; then
  test -f "$TFPLAN_JSON"
  conftest test --policy terraform/policies "$TFPLAN_JSON"
else
  echo "TFPLAN_JSON not set; skipping Terraform plan policy evaluation."
fi
