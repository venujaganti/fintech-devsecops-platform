#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
PYTHON="${PYTHON:-.venv/bin/python}"
"$PYTHON" -m pip_audit -r requirements.txt
"$PYTHON" -m pip_audit -r requirements-dev.txt
