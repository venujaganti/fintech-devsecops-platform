#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:?AWS_REGION is required}"
: "${EKS_CLUSTER_NAME:?EKS_CLUSTER_NAME is required}"
: "${ECR_REPOSITORY_URL:?ECR_REPOSITORY_URL is required}"
: "${IMAGE_TAG:?IMAGE_TAG is required}"
: "${KUSTOMIZE_OVERLAY:?KUSTOMIZE_OVERLAY must be dev or prod}"
case "$KUSTOMIZE_OVERLAY" in dev|prod) ;; *) echo 'Invalid Kustomize overlay.' >&2; exit 2 ;; esac
REPOSITORY_NAME="${ECR_REPOSITORY_URL##*/}"
IMAGE_DIGEST="$(aws ecr describe-images --region "$AWS_REGION" --repository-name "$REPOSITORY_NAME" --image-ids "imageTag=$IMAGE_TAG" --query 'imageDetails[0].imageDigest' --output text)"
[[ "$IMAGE_DIGEST" =~ ^sha256:[a-f0-9]{64}$ ]] || { echo 'Could not resolve an immutable ECR image digest.' >&2; exit 2; }
IMAGE_REF="$ECR_REPOSITORY_URL@$IMAGE_DIGEST"
aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER_NAME"
rendered="$(kubectl kustomize "kubernetes/overlays/$KUSTOMIZE_OVERLAY" | sed "s|REPLACE_WITH_ECR_URI:[^[:space:]]*|$IMAGE_REF|g")"
if grep -q 'REPLACE_WITH_ECR_URI' <<<"$rendered"; then
  echo 'Image placeholder was not replaced.' >&2
  exit 2
fi
printf '%s\n' "$rendered" | kubectl apply --dry-run=server -f -
printf '%s\n' "$rendered" | kubectl apply -f -
kubectl rollout status deployment/fintech-api --namespace fintech --timeout=10m
