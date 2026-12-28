#!/usr/bin/env bash
set -euo pipefail
command -v terraform >/dev/null
command -v checkov >/dev/null
while IFS= read -r -d '' dir; do
  echo "Checking ${dir}"
  terraform -chdir="${dir}" fmt -check -recursive
  terraform -chdir="${dir}" init -backend=false -input=false
  terraform -chdir="${dir}" validate
done < <(find terraform -type f -name '*.tf' -printf '%h\0' | sort -zu)
checkov --directory terraform --quiet --compact
