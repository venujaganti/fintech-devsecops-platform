#!/usr/bin/env bash
set -euo pipefail
: "${IMAGE_NAME:?IMAGE_NAME is required}"
: "${IMAGE_TAG:?IMAGE_TAG is required}"
trivy image --exit-code 1 --severity CRITICAL --ignore-unfixed "${IMAGE_NAME}:${IMAGE_TAG}"
