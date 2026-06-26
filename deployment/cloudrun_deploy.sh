#!/bin/bash

set -e

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
IMAGE_NAME="gcr.io/${PROJECT_ID}/${SERVICE_NAME}:latest"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Building container image..."
gcloud builds submit \
  --tag "${IMAGE_NAME}" \
  --project "${PROJECT_ID}" \
  --ignore-file=.gcloudignore

echo "Deploying to Cloud Run..."
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE_NAME}" \
  --region "${REGION}" \
  --platform managed \
  --allow-unauthenticated \
  --set-env-vars PROJECT_ID="${PROJECT_ID}" \
  --memory 1Gi \
  --cpu 1 \
  --timeout 300 \
  --project "${PROJECT_ID}"

echo "Cloud Run deployment completed."