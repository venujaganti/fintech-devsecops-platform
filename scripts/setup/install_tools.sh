#!/usr/bin/env bash
set -euo pipefail
# This script installs Python project dependencies only. Install Docker,
# Terraform, kubectl, Helm, Trivy, Checkov, and Conftest using their official
# vendor instructions for your operating system; no privileged package
# installation is performed here.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
python3 -m venv application/.venv
application/.venv/bin/python -m pip install --upgrade pip
application/.venv/bin/pip install -r application/requirements-dev.txt
