#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
GATEWAY_ID="fraud-decision-gateway"
UPTIME_NAME="Fraud API Gateway Health Uptime Check"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Getting API Gateway hostname..."
GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

echo "Gateway host: ${GATEWAY_HOST}"

echo
echo "Checking for existing uptime check..."
EXISTING_UPTIME=$(gcloud monitoring uptime list-configs \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${UPTIME_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -n "${EXISTING_UPTIME}" ]]; then
  echo "Uptime check already exists: ${EXISTING_UPTIME}"
else
  echo "Creating uptime check: ${UPTIME_NAME}"

  gcloud monitoring uptime create "${UPTIME_NAME}" \
    --project="${PROJECT_ID}" \
    --resource-type=uptime-url \
    --resource-labels="host=${GATEWAY_HOST},project_id=${PROJECT_ID}" \
    --protocol=https \
    --path=/health \
    --port=443 \
    --request-method=get \
    --status-codes=200 \
    --matcher-content="healthy" \
    --matcher-type=contains-string \
    --period=1 \
    --timeout=10 \
    --regions=asia-pacific,europe,usa-iowa \
    --validate-ssl=true \
    --user-labels=system=fraud_api,environment=poc,component=api_gateway
fi

echo
echo "Uptime checks:"
gcloud monitoring uptime list-configs \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${UPTIME_NAME}\"" \
  --format="table(name,displayName)"

echo
echo "Uptime check setup completed."