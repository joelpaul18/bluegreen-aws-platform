#!/bin/bash
set -euo pipefail

# Settings written by the pipeline like image,color,vertion
source /etc/app.env

# it is for waiting for docker to ready
until docker info >/dev/null 2>&1; do sleep 2; done

# docker hub login details from ssm
DH_USER=$(aws ssm get-parameter --name /app/dockerhub-username \
  --query Parameter.Value --output text --region "$AWS_REGION")
DH_TOKEN=$(aws ssm get-parameter --name /app/dockerhub-token --with-decryption \
  --query Parameter.Value --output text --region "$AWS_REGION")

# Log in pull and logout logout so the token dont left on disk
echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
docker pull "$IMAGE"
docker logout

# remove the old app if any and Start the app
docker rm -f app 2>/dev/null || true
docker run -d \
  --name app \
  --restart unless-stopped \
  -p 8080:8080 \
  -e APP_VERSION="$APP_VERSION" \
  -e COLOR="$COLOR" \
  "$IMAGE"
