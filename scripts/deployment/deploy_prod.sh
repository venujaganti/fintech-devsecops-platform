#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:?Set AWS_REGION}"
: "${EKS_CLUSTER_NAME:?Set EKS_CLUSTER_NAME}"
: "${IMAGE_REF:?Set IMAGE_REF to immutable image reference}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
case "$IMAGE_REF" in *@sha256:*) ;; *) echo 'IMAGE_REF must be pinned by digest (image@sha256:...)' >&2; exit 2 ;; esac
if [[ "${PRODUCTION_APPROVED:-}" != "true" ]]; then
  echo 'Production deployment requires documented human approval; set PRODUCTION_APPROVED=true only after approval.' >&2
  exit 2
fi
aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER_NAME"
kubectl apply --dry-run=server -k kubernetes/overlays/prod
if [[ "${DEPLOY_CONFIRM:-}" != "true" ]]; then
  echo 'Production dry-run complete. Set DEPLOY_CONFIRM=true to proceed.' >&2
  exit 0
fi
kubectl apply -k kubernetes/overlays/prod
kubectl rollout status deployment/fintech-api -n fintech --timeout=10m
