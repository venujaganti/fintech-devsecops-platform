#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:?Set AWS_REGION}"
: "${EKS_CLUSTER_NAME:?Set EKS_CLUSTER_NAME}"
: "${IMAGE_REF:?Set IMAGE_REF to immutable image reference}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
case "$IMAGE_REF" in *@sha256:*) ;; *) echo 'IMAGE_REF must be pinned by digest (image@sha256:...)' >&2; exit 2 ;; esac
aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER_NAME"
kubectl kustomize kubernetes/overlays/dev >/dev/null
kubectl apply --dry-run=server -k kubernetes/overlays/dev
if [[ "${DEPLOY_CONFIRM:-}" != "true" ]]; then
  echo 'Dry-run complete. Set DEPLOY_CONFIRM=true to perform the deployment.' >&2
  exit 0
fi
kubectl apply -k kubernetes/overlays/dev
kubectl rollout status deployment/fintech-api -n fintech --timeout=5m
