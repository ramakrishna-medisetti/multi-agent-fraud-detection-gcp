#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
SERVICE_NAME="agentic-fraud-decision-api"
GATEWAY_ID="fraud-decision-gateway"
SECRET_NAME="fraud-api-key"
RUNTIME_SA="fraud-decision-api-sa@${PROJECT_ID}.iam.gserviceaccount.com"

cd "$(dirname "$0")/.."

OLD_KEY_FILE="/tmp/week18_old_api_key.txt"
NEW_KEY_FILE="/tmp/week18_new_api_key.txt"

cleanup() {
  rm -f "${OLD_KEY_FILE}" "${NEW_KEY_FILE}"
}
trap cleanup EXIT

echo "========================================"
echo "Week 18 API Key Rotation"
echo "========================================"

echo
echo "1. Capturing current API key for post-rotation negative test"
gcloud secrets versions access latest \
  --secret="${SECRET_NAME}" \
  --project="${PROJECT_ID}" | tr -d '\r\n' > "${OLD_KEY_FILE}"

echo "Current key captured in temporary file."

echo
echo "2. Creating new API key secret version"
openssl rand -hex 32 | tr -d '\r\n' > "${NEW_KEY_FILE}"

gcloud secrets versions add "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --data-file="${NEW_KEY_FILE}"

echo "New API key version added to Secret Manager."

echo
echo "3. Forcing Cloud Run to use latest secret version"

gcloud run services update "${SERVICE_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --service-account="${RUNTIME_SA}" \
  --update-env-vars=PROJECT_ID="${PROJECT_ID}",API_AUTH_ENABLED="true" \
  --update-secrets=API_KEY="${SECRET_NAME}:latest"

echo "Cloud Run updated to latest secret version."

echo
echo "4. Waiting for Cloud Run revision readiness"
sleep 20

echo
echo "5. Resolving API Gateway URL"

GATEWAY_HOST=$(gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(defaultHostname)")

GATEWAY_URL="https://${GATEWAY_HOST}"

echo "Gateway URL: ${GATEWAY_URL}"

echo
echo "6. Validating old API key is rejected"

OLD_KEY=$(cat "${OLD_KEY_FILE}")

OLD_KEY_STATUS=$(curl -s -o /tmp/week18_old_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${OLD_KEY}" \
  --data @rag/output/api_fraud_decision_request.json)

echo "Old key status: ${OLD_KEY_STATUS}"

if [[ "${OLD_KEY_STATUS}" != "403" ]]; then
  echo "ERROR: Old API key should be rejected with 403."
  cat /tmp/week18_old_key_response.json
  exit 1
fi

echo "Old API key rejection validation passed."

echo
echo "7. Validating new API key succeeds"

NEW_KEY=$(cat "${NEW_KEY_FILE}")

NEW_KEY_STATUS=$(curl -s -o /tmp/week18_new_key_response.json -w "%{http_code}" \
  -X POST "${GATEWAY_URL}/fraud-decision" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: ${NEW_KEY}" \
  --data @rag/output/api_fraud_decision_request.json)

echo "New key status: ${NEW_KEY_STATUS}"

if [[ "${NEW_KEY_STATUS}" != "200" ]]; then
  echo "ERROR: New API key should succeed with 200."
  cat /tmp/week18_new_key_response.json
  exit 1
fi

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/week18_new_key_response.json") as f:
    data = json.load(f)
print(data.get("final_action"))
PY
)

if [[ "${FINAL_ACTION}" != "BLOCK" ]]; then
  echo "ERROR: Expected final_action BLOCK but got ${FINAL_ACTION}"
  exit 1
fi

echo "New API key validation passed."

echo
echo "8. Direct Cloud Run lockdown validation"

CLOUD_RUN_URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(status.url)")

DIRECT_STATUS=$(curl -s -o /tmp/week18_rotation_direct_cloudrun.txt -w "%{http_code}" \
  "${CLOUD_RUN_URL}/health")

echo "Direct Cloud Run status: ${DIRECT_STATUS}"

if [[ "${DIRECT_STATUS}" != "403" ]]; then
  echo "ERROR: Direct Cloud Run access should remain blocked."
  cat /tmp/week18_rotation_direct_cloudrun.txt
  exit 1
fi

echo "Direct Cloud Run lockdown validation passed."

echo
echo "9. BigQuery audit validation"

bq query --use_legacy_sql=false \
"SELECT
   COUNT(*) AS decision_count,
   MAX(created_at) AS latest_decision_timestamp
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`"

echo
echo "10. Secret versions"

gcloud secrets versions list "${SECRET_NAME}" \
  --project="${PROJECT_ID}" \
  --format="table(name,state,createTime)"

echo
echo "========================================"
echo "Week 18 API key rotation completed successfully."
echo "========================================"