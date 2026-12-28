#!/usr/bin/env bash
set -euo pipefail
IMAGE_NAME="${IMAGE_NAME:-fintech-payment-api}"
IMAGE_TAG="${IMAGE_TAG:-local}"
docker build --pull --tag "${IMAGE_NAME}:${IMAGE_TAG}" application
