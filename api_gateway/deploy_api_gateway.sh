#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"

API_ID="fraud-decision-api"
GATEWAY_ID="fraud-decision-gateway"
CONFIG_ID="fraud-decision-api-config-$(date +%Y%m%d%H%M%S)"

GATEWAY_SA_NAME="api-gateway-invoker-sa"
GATEWAY_SA_EMAIL="${GATEWAY_SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

OPENAPI_SPEC="api_gateway/openapi-fraud-api.yaml"

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Enabling API Gateway services..."
gcloud services enable \
  apigateway.googleapis.com \
  servicemanagement.googleapis.com \
  servicecontrol.googleapis.com \
  run.googleapis.com \
  --project "${PROJECT_ID}"

echo "Getting Cloud Run service URL..."
SERVICE_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --format="value(status.url)")

echo "Cloud Run service URL: ${SERVICE_URL}"

echo "Ensuring API Gateway backend service account exists..."
gcloud iam service-accounts describe "${GATEWAY_SA_EMAIL}" \
  --project "${PROJECT_ID}" >/dev/null 2>&1 || \
gcloud iam service-accounts create "${GATEWAY_SA_NAME}" \
  --display-name="API Gateway Invoker Service Account" \
  --project "${PROJECT_ID}"

echo "Granting Cloud Run Invoker to API Gateway service account..."
gcloud run services add-iam-policy-binding "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --member="serviceAccount:${GATEWAY_SA_EMAIL}" \
  --role="roles/run.invoker"

echo "Generating OpenAPI spec..."
cat > "${OPENAPI_SPEC}" <<EOF
swagger: '2.0'
info:
  title: Agentic Fraud Decision API
  description: API Gateway front door for the Agentic Fraud Decision API on Cloud Run.
  version: 1.0.0
schemes:
  - https
produces:
  - application/json
consumes:
  - application/json

x-google-backend:
  address: ${SERVICE_URL}
  protocol: h2

paths:
  /health:
    get:
      summary: Health check endpoint
      operationId: healthCheck
      responses:
        '200':
          description: Service health response
          schema:
            type: object

  /fraud-decision:
    post:
      summary: Protected fraud decision endpoint
      operationId: fraudDecision
      parameters:
        - in: body
          name: request
          required: true
          schema:
            type: object
      responses:
        '200':
          description: Fraud decision response
          schema:
            type: object
        '401':
          description: Missing API key
        '403':
          description: Invalid API key
EOF

echo "OpenAPI spec created at ${OPENAPI_SPEC}"

echo "Ensuring API Gateway API exists..."
gcloud api-gateway apis describe "${API_ID}" \
  --project "${PROJECT_ID}" >/dev/null 2>&1 || \
gcloud api-gateway apis create "${API_ID}" \
  --project "${PROJECT_ID}"

echo "Creating API Gateway config: ${CONFIG_ID}"
gcloud api-gateway api-configs create "${CONFIG_ID}" \
  --api="${API_ID}" \
  --openapi-spec="${OPENAPI_SPEC}" \
  --backend-auth-service-account="${GATEWAY_SA_EMAIL}" \
  --project="${PROJECT_ID}"

echo "Creating or updating API Gateway..."
if gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" >/dev/null 2>&1; then

  echo "Gateway exists. Updating to new config..."
  gcloud api-gateway gateways update "${GATEWAY_ID}" \
    --api="${API_ID}" \
    --api-config="${CONFIG_ID}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}"

else
  echo "Gateway does not exist. Creating..."
  gcloud api-gateway gateways create "${GATEWAY_ID}" \
    --api="${API_ID}" \
    --api-config="${CONFIG_ID}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}"
fi

echo "Gateway details:"
gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="yaml(name,defaultHostname,state,apiConfig)"

GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

echo
echo "API Gateway deployment completed."
echo "Gateway URL: https://${GATEWAY_HOST}"