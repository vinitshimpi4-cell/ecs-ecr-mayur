#!/bin/bash
set -euo pipefail
AWS_REGION="${AWS_REGION:-ap-south-1}"
REPO="streamflix"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
aws ecr describe-repositories --repository-names "$REPO" --region "$AWS_REGION" >/dev/null 2>&1 || aws ecr create-repository --repository-name "$REPO" --region "$AWS_REGION"
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build -t "$REPO:latest" .
docker tag "$REPO:latest" "$REGISTRY/$REPO:latest"
docker push "$REGISTRY/$REPO:latest"
echo "Pushed: $REGISTRY/$REPO:latest"
