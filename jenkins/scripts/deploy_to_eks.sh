#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:?AWS_REGION is required}"
: "${EKS_CLUSTER_NAME:?EKS_CLUSTER_NAME is required}"
: "${KUSTOMIZE_OVERLAY:?KUSTOMIZE_OVERLAY must be dev or prod}"
case "${KUSTOMIZE_OVERLAY}" in dev|prod) ;; *) echo "Invalid overlay" >&2; exit 2 ;; esac
aws eks update-kubeconfig --region "${AWS_REGION}" --name "${EKS_CLUSTER_NAME}"
kubectl apply --dry-run=server -k "kubernetes/overlays/${KUSTOMIZE_OVERLAY}"
kubectl apply -k "kubernetes/overlays/${KUSTOMIZE_OVERLAY}"
kubectl rollout status deployment/fintech-api --namespace fintech --timeout=5m
