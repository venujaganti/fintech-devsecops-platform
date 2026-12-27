#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
python3 -m pytest --junitxml=test-results.xml --cov=app --cov-report=term-missing --cov-report=xml
