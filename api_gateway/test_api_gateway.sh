#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
GATEWAY_ID="fraud-decision-gateway"
SECRET_NAME="fraud-api-key"

cd "$(dirname "$0")/.."

GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

GATEWAY_URL="https://${GATEWAY_HOST}"

API_KEY=$(gcloud secrets versions access latest \
  --secret="${SECRET_NAME}" \
  --project="${PROJECT_ID}" | tr -d '\r\n')

echo "Testing API Gateway URL: ${GATEWAY_URL}"

echo
echo "Gateway health check:"
curl -s "${GATEWAY_URL}/health" | python -m json.tool

echo
echo "Gateway fraud decision without API key:"
NO_KEY_STATUS=$(curl -s -o /tmp/gateway_no_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  --data @rag/output/api_fraud_decision_request.json)

echo "HTTP status: ${NO_KEY_STATUS}"
cat /tmp/gateway_no_key_response.json | python -m json.tool

echo
echo "Gateway fraud decision with wrong API key:"
WRONG_KEY_STATUS=$(curl -s -o /tmp/gateway_wrong_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: wrong-key" \
  --data @rag/output/api_fraud_decision_request.json)

echo "HTTP status: ${WRONG_KEY_STATUS}"
cat /tmp/gateway_wrong_key_response.json | python -m json.tool

echo
echo "Gateway fraud decision with valid API key:"
curl -s -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${API_KEY}" \
  --data @rag/output/api_fraud_decision_request.json | python -m json.tool

echo
echo "BigQuery decision count:"
bq query --use_legacy_sql=false \
"SELECT COUNT(*) AS decision_count
 FROM \`agentic-fraud-poc-1782221815.fraud_audit.agent_decisions\`"