#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
PYTHON=application/.venv/bin/python
test -x "$PYTHON" || { echo 'Run make install first.' >&2; exit 1; }
"$PYTHON" -m pytest --cov=application/app --cov-report=term-missing application/tests
