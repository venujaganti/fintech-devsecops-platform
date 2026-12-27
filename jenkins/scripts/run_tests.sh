#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
PYTHON="${PYTHON:-.venv/bin/python}"
"$PYTHON" -m pytest --junitxml=test-results.xml --cov=app --cov-report=term-missing --cov-report=xml
