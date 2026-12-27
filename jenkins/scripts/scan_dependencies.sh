#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
python3 -m pip_audit -r requirements.txt
python3 -m pip_audit -r requirements-dev.txt
