#!/bin/bash

set -e

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
SECRET_NAME="fraud-api-key"

cd "$(dirname "$0")/.."

SERVICE_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --format="value(status.url)")

API_KEY=$(gcloud secrets versions access latest \
  --secret="${SECRET_NAME}" \
  --project="${PROJECT_ID}" | tr -d '\r\n')

echo "Testing service URL: ${SERVICE_URL}"

echo
echo "Health check:"
curl -s "${SERVICE_URL}/health" | python -m json.tool

echo
echo "Unauthorized fraud decision request:"
NO_KEY_STATUS=$(curl -s -o /tmp/no_key_response.json -w "%{http_code}" \
  -X POST "${SERVICE_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  --data @rag/output/api_fraud_decision_request.json)

echo "HTTP status: ${NO_KEY_STATUS}"
cat /tmp/no_key_response.json | python -m json.tool

echo
echo "Wrong API key fraud decision request:"
WRONG_KEY_STATUS=$(curl -s -o /tmp/wrong_key_response.json -w "%{http_code}" \
  -X POST "${SERVICE_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: wrong-key" \
  --data @rag/output/api_fraud_decision_request.json)

echo "HTTP status: ${WRONG_KEY_STATUS}"
cat /tmp/wrong_key_response.json | python -m json.tool

echo
echo "Authorized fraud decision request:"
curl -s -X POST "${SERVICE_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${API_KEY}" \
  --data @rag/output/api_fraud_decision_request.json | python -m json.tool

echo
echo "BigQuery decision count:"
bq query --use_legacy_sql=false \
"SELECT COUNT(*) AS decision_count
 FROM \`agentic-fraud-poc-1782221815.fraud_audit.agent_decisions\`"