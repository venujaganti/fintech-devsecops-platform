#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:?Set AWS_REGION}"
: "${EKS_CLUSTER_NAME:?Set EKS_CLUSTER_NAME}"
: "${IMAGE_REF:?Set IMAGE_REF to immutable image reference}"
case "$IMAGE_REF" in *@sha256:*) ;; *) echo 'IMAGE_REF must be pinned by digest (image@sha256:...)' >&2; exit 2 ;; esac
[[ "$IMAGE_REF" =~ ^[a-zA-Z0-9._:/@-]+$ ]] || { echo 'IMAGE_REF contains unsupported characters.' >&2; exit 2; }
if [[ "${PRODUCTION_APPROVED:-}" != "true" ]]; then
  echo 'Production deployment requires documented human approval; set PRODUCTION_APPROVED=true only after approval.' >&2
  exit 2
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
OVERLAY=kubernetes/overlays/prod
aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER_NAME"
rendered="$(kubectl kustomize "$OVERLAY" | sed "s|REPLACE_WITH_ECR_URI:REPLACE_WITH_IMMUTABLE_TAG|$IMAGE_REF|g")"
if grep -q 'REPLACE_WITH_ECR_URI' <<<"$rendered"; then
  echo 'Image placeholder was not replaced.' >&2
  exit 2
fi
printf '%s\n' "$rendered" | kubectl apply --dry-run=server -f -
if [[ "${DEPLOY_CONFIRM:-}" != "true" ]]; then
  echo 'Production server-side dry-run complete. Set DEPLOY_CONFIRM=true only after change approval.' >&2
  exit 0
fi
printf '%s\n' "$rendered" | kubectl apply -f -
kubectl rollout status deployment/fintech-api -n fintech --timeout=10m
