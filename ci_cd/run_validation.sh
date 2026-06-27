#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
GATEWAY_ID="fraud-decision-gateway"
SECRET_NAME="fraud-api-key"

cd "$(dirname "$0")/.."

echo "========================================"
echo "Week 15 CI/CD Validation"
echo "========================================"

echo
echo "1. Python compile validation"
source rag/.venv/bin/activate

python -m py_compile \
  api/security.py \
  api/logging_utils.py \
  api/schemas.py \
  api/main.py \
  agents/agent_state.py \
  agents/retrieval_agent.py \
  agents/analysis_agent.py \
  agents/governance_agent.py \
  agents/decision_agent.py \
  agents/multi_agent_orchestrator.py \
  rag/retrieve_policy_context.py \
  rag/ingest_knowledge_base.py

echo "Python compile validation passed."

echo
echo "2. Git whitespace validation"
git diff --check
echo "Git whitespace validation passed."

echo
echo "3. Cloud Run direct access lockdown validation"
CLOUD_RUN_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --project "${PROJECT_ID}" \
  --format="value(status.url)")

DIRECT_STATUS=$(curl -s -o /tmp/direct_cloudrun_validation_response.txt -w "%{http_code}" \
  "${CLOUD_RUN_URL}/health")

echo "Direct Cloud Run status: ${DIRECT_STATUS}"

if [[ "${DIRECT_STATUS}" != "403" ]]; then
  echo "ERROR: Direct Cloud Run access should be blocked with 403."
  exit 1
fi

echo "Cloud Run direct access lockdown validation passed."

echo
echo "4. API Gateway endpoint validation"
GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

GATEWAY_URL="https://${GATEWAY_HOST}"

HEALTH_STATUS=$(curl -s -o /tmp/gateway_health_response.json -w "%{http_code}" \
  "${GATEWAY_URL}/health")

echo "Gateway health status: ${HEALTH_STATUS}"

if [[ "${HEALTH_STATUS}" != "200" ]]; then
  echo "ERROR: Gateway health check failed."
  cat /tmp/gateway_health_response.json
  exit 1
fi

echo
echo "5. API security validation through gateway"

NO_KEY_STATUS=$(curl -s -o /tmp/gateway_no_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Gateway no-key status: ${NO_KEY_STATUS}"

if [[ "${NO_KEY_STATUS}" != "401" ]]; then
  echo "ERROR: Missing API key should return 401."
  cat /tmp/gateway_no_key_response.json
  exit 1
fi

WRONG_KEY_STATUS=$(curl -s -o /tmp/gateway_wrong_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: wrong-key" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Gateway wrong-key status: ${WRONG_KEY_STATUS}"

if [[ "${WRONG_KEY_STATUS}" != "403" ]]; then
  echo "ERROR: Wrong API key should return 403."
  cat /tmp/gateway_wrong_key_response.json
  exit 1
fi

echo
echo "6. Authorized gateway fraud decision validation"

API_KEY=$(gcloud secrets versions access latest \
  --secret="${SECRET_NAME}" \
  --project="${PROJECT_ID}" | tr -d '\r\n')

curl -s -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${API_KEY}" \
  --data @rag/output/api_fraud_decision_request.json > /tmp/gateway_authorized_response.json

cat /tmp/gateway_authorized_response.json | python -m json.tool

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/gateway_authorized_response.json") as f:
    data = json.load(f)
print(data.get("final_action"))
PY
)

DECISION_STATUS=$(python - <<'PY'
import json
with open("/tmp/gateway_authorized_response.json") as f:
    data = json.load(f)
print(data.get("decision_status"))
PY
)

if [[ "${FINAL_ACTION}" != "BLOCK" ]]; then
  echo "ERROR: Expected final_action BLOCK but got ${FINAL_ACTION}"
  exit 1
fi

if [[ "${DECISION_STATUS}" != "APPROVED_FOR_ACTION" ]]; then
  echo "ERROR: Expected decision_status APPROVED_FOR_ACTION but got ${DECISION_STATUS}"
  exit 1
fi

echo "Authorized gateway fraud decision validation passed."

echo
echo "7. BigQuery audit validation"
bq query --use_legacy_sql=false \
"SELECT COUNT(*) AS decision_count
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`"

echo
echo "========================================"
echo "Week 15 CI/CD validation completed successfully."
echo "========================================"