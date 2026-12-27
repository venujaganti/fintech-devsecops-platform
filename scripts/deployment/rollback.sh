#!/usr/bin/env bash
set -euo pipefail
NAMESPACE="${NAMESPACE:-fintech}"
DEPLOYMENT="${DEPLOYMENT:-fintech-api}"
kubectl rollout history "deployment/$DEPLOYMENT" --namespace "$NAMESPACE"
if [[ "${ROLLBACK_CONFIRM:-}" != "true" ]]; then
  echo 'Set ROLLBACK_CONFIRM=true after reviewing rollout history to execute rollback.' >&2
  exit 0
fi
kubectl rollout undo "deployment/$DEPLOYMENT" --namespace "$NAMESPACE"
kubectl rollout status "deployment/$DEPLOYMENT" --namespace "$NAMESPACE" --timeout=5m
