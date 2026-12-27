#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
PYTHON="${PYTHON:-.venv/bin/python}"
"$PYTHON" -m ruff check app tests
