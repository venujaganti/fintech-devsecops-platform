#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
docker compose up --build -d
printf '%s\n' 'API: http://127.0.0.1:8000' 'Docs: http://127.0.0.1:8000/docs' 'Metrics: http://127.0.0.1:8000/metrics'
