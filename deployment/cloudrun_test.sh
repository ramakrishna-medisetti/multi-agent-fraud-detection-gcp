#!/bin/bash

set -e

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"

cd "$(dirname "$0")/.."

SERVICE_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --format="value(status.url)")

echo "Testing service URL: ${SERVICE_URL}"

echo
echo "Health check:"
curl -s "${SERVICE_URL}/health" | python -m json.tool

echo
echo "Fraud decision request:"
curl -s -X POST "${SERVICE_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  --data @rag/output/api_fraud_decision_request.json | python -m json.tool

echo
echo "BigQuery decision count:"
bq query --use_legacy_sql=false \
"SELECT COUNT(*) AS decision_count
 FROM \`agentic-fraud-poc-1782221815.fraud_audit.agent_decisions\`"