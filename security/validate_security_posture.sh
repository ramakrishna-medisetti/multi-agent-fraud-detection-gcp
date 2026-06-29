#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
GATEWAY_ID="fraud-decision-gateway"
GATEWAY_SA="api-gateway-invoker-sa@${PROJECT_ID}.iam.gserviceaccount.com"
RUNTIME_SA="fraud-decision-api-sa@${PROJECT_ID}.iam.gserviceaccount.com"
SECRET_NAME="fraud-api-key"

cd "$(dirname "$0")/.."

echo "========================================"
echo "Week 18 Security Posture Validation"
echo "========================================"

echo
echo "1. API Gateway status validation"

gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="yaml(defaultHostname,state)"

echo
echo "2. Cloud Run direct public access validation"

CLOUD_RUN_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(status.url)")

DIRECT_STATUS=$(curl -s -o /tmp/week18_direct_cloudrun_response.txt -w "%{http_code}" \
  "${CLOUD_RUN_URL}/health")

echo "Direct Cloud Run status: ${DIRECT_STATUS}"

if [[ "${DIRECT_STATUS}" != "403" ]]; then
  echo "ERROR: Direct Cloud Run access must remain blocked."
  cat /tmp/week18_direct_cloudrun_response.txt
  exit 1
fi

echo "Direct Cloud Run lockdown validation passed."

echo
echo "3. Cloud Run IAM validation"

IAM_POLICY_JSON=$(gcloud run services get-iam-policy "${SERVICE_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format=json)

if echo "${IAM_POLICY_JSON}" | grep -q '"allUsers"'; then
  echo "ERROR: allUsers still has access to Cloud Run."
  exit 1
fi

if ! echo "${IAM_POLICY_JSON}" | grep -q "${GATEWAY_SA}"; then
  echo "ERROR: API Gateway service account does not have Cloud Run Invoker."
  exit 1
fi

echo "Cloud Run IAM validation passed."

echo
echo "4. Cloud Run runtime service account validation"

ACTIVE_RUNTIME_SA=$(gcloud run services describe "${SERVICE_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(spec.template.spec.serviceAccountName)")

echo "Runtime service account: ${ACTIVE_RUNTIME_SA}"

if [[ "${ACTIVE_RUNTIME_SA}" != "${RUNTIME_SA}" ]]; then
  echo "ERROR: Unexpected Cloud Run runtime service account."
  exit 1
fi

echo "Runtime service account validation passed."

echo
echo "5. Secret Manager version validation"

SECRET_VERSION_COUNT=$(gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --filter="state=ENABLED" \
  --format="value(name)" | wc -l)

echo "Enabled secret versions: ${SECRET_VERSION_COUNT}"

if [[ "${SECRET_VERSION_COUNT}" -lt 1 ]]; then
  echo "ERROR: No enabled API key secret versions found."
  exit 1
fi

echo "Secret Manager version validation passed."

echo
echo "6. API Gateway security behavior validation"

GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

GATEWAY_URL="https://${GATEWAY_HOST}"

NO_KEY_STATUS=$(curl -s -o /tmp/week18_no_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Gateway no-key status: ${NO_KEY_STATUS}"

if [[ "${NO_KEY_STATUS}" != "401" ]]; then
  echo "ERROR: Missing API key should return 401."
  cat /tmp/week18_no_key_response.json
  exit 1
fi

WRONG_KEY_STATUS=$(curl -s -o /tmp/week18_wrong_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: wrong-key" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Gateway wrong-key status: ${WRONG_KEY_STATUS}"

if [[ "${WRONG_KEY_STATUS}" != "403" ]]; then
  echo "ERROR: Wrong API key should return 403."
  cat /tmp/week18_wrong_key_response.json
  exit 1
fi

API_KEY=$(gcloud secrets versions access latest \
  --secret="${SECRET_NAME}" \
  --project="${PROJECT_ID}" | tr -d '\r\n')

AUTHORIZED_STATUS=$(curl -s -o /tmp/week18_authorized_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${API_KEY}" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Gateway authorized status: ${AUTHORIZED_STATUS}"

if [[ "${AUTHORIZED_STATUS}" != "200" ]]; then
  echo "ERROR: Valid API key should return 200."
  cat /tmp/week18_authorized_response.json
  exit 1
fi

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/week18_authorized_response.json") as f:
    data = json.load(f)
print(data.get("final_action"))
PY
)

if [[ "${FINAL_ACTION}" != "BLOCK" ]]; then
  echo "ERROR: Expected final_action BLOCK but got ${FINAL_ACTION}"
  exit 1
fi

echo "API Gateway security behavior validation passed."

echo
echo "7. BigQuery audit validation"

bq query --use_legacy_sql=false \
"SELECT
   COUNT(*) AS decision_count,
   MAX(created_at) AS latest_decision_timestamp
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`"

echo
echo "========================================"
echo "Week 18 security posture validation completed successfully."
echo "========================================"