#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
REGION="us-central1"
GATEWAY_ID="fraud-decision-gateway"
UPTIME_NAME="Fraud API Gateway Health Uptime Check"
CHANNEL_DISPLAY_NAME="Fraud API PubSub Alerts Channel"
UPTIME_POLICY_NAME="Fraud API Gateway - Uptime Check Failed"
TOPIC_NAME="fraud-alerts-topic"
SUBSCRIPTION_NAME="fraud-alerts-subscription"

cd "$(dirname "$0")/.."

echo "========================================"
echo "Week 17 SLO and Uptime Validation"
echo "========================================"

echo
echo "1. Gateway status validation"

gcloud api-gateway gateways describe "${GATEWAY_ID}" \
  --location="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="yaml(defaultHostname,state)"

echo
echo "2. Uptime check validation"

UPTIME_RESOURCE=$(gcloud monitoring uptime list-configs \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${UPTIME_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${UPTIME_RESOURCE}" ]]; then
  echo "ERROR: Uptime check not found."
  exit 1
fi

echo "Uptime check found: ${UPTIME_RESOURCE}"

echo
echo "3. Notification channel validation"

CHANNEL_NAME=$(gcloud beta monitoring channels list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${CHANNEL_DISPLAY_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${CHANNEL_NAME}" ]]; then
  echo "ERROR: Notification channel not found."
  exit 1
fi

echo "Notification channel found: ${CHANNEL_NAME}"

echo
echo "4. Pub/Sub alert topic validation"

gcloud pubsub topics describe "${TOPIC_NAME}" \
  --project="${PROJECT_ID}" \
  --format="value(name)" >/dev/null

gcloud pubsub subscriptions describe "${SUBSCRIPTION_NAME}" \
  --project="${PROJECT_ID}" \
  --format="value(name)" >/dev/null

echo "Pub/Sub topic and subscription found."

echo
echo "5. Uptime alert policy validation"

POLICY_NAME=$(gcloud monitoring policies list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${UPTIME_POLICY_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${POLICY_NAME}" ]]; then
  echo "ERROR: Uptime alert policy not found."
  exit 1
fi

echo "Uptime alert policy found: ${POLICY_NAME}"

echo
echo "6. API Gateway live validation"

./api_gateway/test_api_gateway.sh

echo
echo "7. BigQuery audit validation"

TIMESTAMP_COLUMN=$(bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=csv \
"SELECT column_name
 FROM \`${PROJECT_ID}.fraud_audit.INFORMATION_SCHEMA.COLUMNS\`
 WHERE table_name = 'agent_decisions'
   AND data_type IN ('TIMESTAMP', 'DATETIME')
 ORDER BY
   CASE column_name
     WHEN 'decision_timestamp' THEN 1
     WHEN 'created_at' THEN 2
     WHEN 'created_timestamp' THEN 3
     WHEN 'inserted_at' THEN 4
     WHEN 'event_timestamp' THEN 5
     ELSE 99
   END
 LIMIT 1" | tail -n +2 | head -n 1 || true)

if [[ -n "${TIMESTAMP_COLUMN}" ]]; then
  echo "Using timestamp column: ${TIMESTAMP_COLUMN}"

  bq query --use_legacy_sql=false \
"SELECT
   COUNT(*) AS decision_count,
   MAX(\`${TIMESTAMP_COLUMN}\`) AS latest_decision_timestamp
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`"
else
  echo "No TIMESTAMP/DATETIME column found. Running count-only audit validation."

  bq query --use_legacy_sql=false \
"SELECT
   COUNT(*) AS decision_count
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`"
fi

echo
echo "8. Direct Cloud Run lockdown validation"

CLOUD_RUN_URL=$(gcloud run services describe agentic-fraud-decision-api \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --format="value(status.url)")

DIRECT_STATUS=$(curl -s -o /tmp/week17_direct_cloudrun_response.txt -w "%{http_code}" \
  "${CLOUD_RUN_URL}/health")

echo "Direct Cloud Run status: ${DIRECT_STATUS}"

if [[ "${DIRECT_STATUS}" != "403" ]]; then
  echo "ERROR: Direct Cloud Run access should remain blocked."
  cat /tmp/week17_direct_cloudrun_response.txt
  exit 1
fi

echo "Direct Cloud Run lockdown validation passed."

echo
echo "========================================"
echo "Week 17 SLO and uptime validation completed successfully."
echo "========================================"