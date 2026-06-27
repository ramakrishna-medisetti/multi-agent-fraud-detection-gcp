#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
DASHBOARD_NAME="Agentic Fraud API Operations Dashboard"

cd "$(dirname "$0")/.."

echo "========================================"
echo "Week 16 Monitoring Validation"
echo "========================================"

echo
echo "1. Logs-based metric validation"

for METRIC in \
  fraud_decision_completed_count \
  fraud_decision_failed_count \
  fraud_api_request_completed_count \
  fraud_api_unauthorized_count \
  fraud_api_server_error_count
do
  echo "Checking metric: ${METRIC}"
  gcloud logging metrics describe "${METRIC}" \
    --project="${PROJECT_ID}" \
    --format="value(name)" >/dev/null
done

echo "All logs-based metrics exist."

echo
echo "2. Dashboard validation"

DASHBOARD=$(gcloud monitoring dashboards list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${DASHBOARD_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${DASHBOARD}" ]]; then
  echo "ERROR: Dashboard not found: ${DASHBOARD_NAME}"
  exit 1
fi

echo "Dashboard found: ${DASHBOARD}"

echo
echo "3. Alert policy validation"

for POLICY in \
  "Fraud API - Server Errors Detected" \
  "Fraud API - Decision Workflow Failures" \
  "Fraud API - Unauthorized Request Spike"
do
  echo "Checking policy: ${POLICY}"
  FOUND_POLICY=$(gcloud monitoring policies list \
    --project="${PROJECT_ID}" \
    --filter="displayName=\"${POLICY}\"" \
    --format="value(name)" | head -n 1 || true)

  if [[ -z "${FOUND_POLICY}" ]]; then
    echo "ERROR: Alert policy not found: ${POLICY}"
    exit 1
  fi

  echo "Policy found: ${FOUND_POLICY}"
done

echo
echo "4. Generate fresh API activity"

./api_gateway/test_api_gateway.sh

echo
echo "5. Recent operational logs"

gcloud logging read \
'resource.type="cloud_run_revision"
 AND resource.labels.service_name="agentic-fraud-decision-api"
 AND (
   jsonPayload.message="fraud_decision_completed"
   OR jsonPayload.message="api_request_completed"
   OR httpRequest.status>=400
 )' \
--project="${PROJECT_ID}" \
--limit=10 \
--format="table(timestamp,severity,jsonPayload.message,jsonPayload.request_id,jsonPayload.transaction_id,jsonPayload.final_action,httpRequest.status)"

echo
echo "========================================"
echo "Week 16 monitoring validation completed successfully."
echo "========================================"