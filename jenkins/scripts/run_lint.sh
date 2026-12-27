#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../application"
python3 -m ruff check app tests
