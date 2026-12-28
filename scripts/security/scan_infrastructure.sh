#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
terraform fmt -check -recursive terraform
checkov --directory terraform --quiet --compact
checkov --directory kubernetes --framework kubernetes --quiet --compact
