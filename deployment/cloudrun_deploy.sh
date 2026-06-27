#!/bin/bash

set -e

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
REPOSITORY_NAME="fraud-platform-repo"
SERVICE_ACCOUNT_NAME="fraud-decision-api-sa"
SERVICE_ACCOUNT_EMAIL="${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
IMAGE_NAME="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPOSITORY_NAME}/${SERVICE_NAME}:latest"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Enabling required APIs..."
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com
gcloud services enable artifactregistry.googleapis.com
gcloud services enable bigquery.googleapis.com
gcloud services enable iam.googleapis.com

echo "Ensuring service account exists..."
gcloud iam service-accounts create "${SERVICE_ACCOUNT_NAME}" \
  --display-name="Fraud Decision API Service Account" \
  --project="${PROJECT_ID}" || true

echo "Granting BigQuery permissions..."
gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SERVICE_ACCOUNT_EMAIL}" \
  --role="roles/bigquery.dataEditor" \
  --quiet

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SERVICE_ACCOUNT_EMAIL}" \
  --role="roles/bigquery.jobUser" \
  --quiet

echo "Building container image..."
gcloud builds submit \
  --config deployment/cloudbuild.yaml \
  --substitutions _IMAGE_NAME="${IMAGE_NAME}" \
  --project "${PROJECT_ID}" \
  --ignore-file=.gcloudignore

echo "Deploying to Cloud Run..."
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE_NAME}" \
  --region "${REGION}" \
  --platform managed \
  --no-allow-unauthenticated \
  --service-account="${SERVICE_ACCOUNT_EMAIL}" \
  --set-env-vars PROJECT_ID="${PROJECT_ID}",API_AUTH_ENABLED="true" \
  --set-secrets API_KEY="fraud-api-key:latest" \
  --memory 1Gi \
  --cpu 1 \
  --timeout 300 \
  --project "${PROJECT_ID}"

SERVICE_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --format="value(status.url)")

echo "Cloud Run deployment completed."
echo "Service URL: ${SERVICE_URL}"