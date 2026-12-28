#!/usr/bin/env bash
set -euo pipefail
cat <<'NOTICE'
This project deliberately does not run terraform destroy automatically.
Review AWS resources, persistent data, state backups, and estimated charges.
If cleanup is approved, run terraform plan -destroy in the intended environment,
review the plan, and obtain explicit human approval before terraform destroy.
NOTICE
