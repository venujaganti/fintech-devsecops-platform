#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
PYTHON=application/.venv/bin/python
test -x "$PYTHON" || { echo 'Run make install first.' >&2; exit 1; }
"$PYTHON" -m bandit -r application/app -ll
"$PYTHON" -m pip_audit -r application/requirements.txt
