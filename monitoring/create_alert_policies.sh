#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
POLICY_DIR="monitoring/alert_policies"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

mkdir -p "${POLICY_DIR}"

create_policy_if_missing() {
  local display_name="$1"
  local policy_file="$2"

  echo
  echo "Checking alert policy: ${display_name}"

  EXISTING_POLICY=$(gcloud monitoring policies list \
    --project="${PROJECT_ID}" \
    --filter="displayName=\"${display_name}\"" \
    --format="value(name)" | head -n 1 || true)

  if [[ -n "${EXISTING_POLICY}" ]]; then
    echo "Policy already exists: ${display_name}"
    echo "Policy resource: ${EXISTING_POLICY}"
  else
    echo "Creating alert policy: ${display_name}"
    gcloud monitoring policies create \
      --project="${PROJECT_ID}" \
      --policy-from-file="${policy_file}"
  fi
}

cat > "${POLICY_DIR}/fraud_api_server_errors.json" <<EOF
{
  "displayName": "Fraud API - Server Errors Detected",
  "enabled": true,
  "combiner": "OR",
  "documentation": {
    "content": "Server-side 5xx responses were detected for the Agentic Fraud Decision API. Review Cloud Run logs and recent deployments.",
    "mimeType": "text/markdown"
  },
  "conditions": [
    {
      "displayName": "Server error count greater than zero",
      "conditionThreshold": {
        "filter": "metric.type=\"logging.googleapis.com/user/fraud_api_server_error_count\" AND resource.type=\"cloud_run_revision\"",
        "aggregations": [
          {
            "alignmentPeriod": "60s",
            "perSeriesAligner": "ALIGN_DELTA",
            "crossSeriesReducer": "REDUCE_SUM"
          }
        ],
        "comparison": "COMPARISON_GT",
        "thresholdValue": 0,
        "duration": "60s",
        "trigger": {
          "count": 1
        }
      }
    }
  ]
}
EOF

cat > "${POLICY_DIR}/fraud_decision_failures.json" <<EOF
{
  "displayName": "Fraud API - Decision Workflow Failures",
  "enabled": true,
  "combiner": "OR",
  "documentation": {
    "content": "Fraud decision workflow failures were detected. Review fraud_decision_failed logs, BigQuery audit writes, and agent orchestration errors.",
    "mimeType": "text/markdown"
  },
  "conditions": [
    {
      "displayName": "Fraud decision failure count greater than zero",
      "conditionThreshold": {
        "filter": "metric.type=\"logging.googleapis.com/user/fraud_decision_failed_count\" AND resource.type=\"cloud_run_revision\"",
        "aggregations": [
          {
            "alignmentPeriod": "60s",
            "perSeriesAligner": "ALIGN_DELTA",
            "crossSeriesReducer": "REDUCE_SUM"
          }
        ],
        "comparison": "COMPARISON_GT",
        "thresholdValue": 0,
        "duration": "60s",
        "trigger": {
          "count": 1
        }
      }
    }
  ]
}
EOF

cat > "${POLICY_DIR}/fraud_api_unauthorized_spike.json" <<EOF
{
  "displayName": "Fraud API - Unauthorized Request Spike",
  "enabled": true,
  "combiner": "OR",
  "documentation": {
    "content": "Unauthorized or forbidden API requests increased. Review API Gateway usage, API key handling, and potential misuse.",
    "mimeType": "text/markdown"
  },
  "conditions": [
    {
      "displayName": "Unauthorized request count greater than ten in five minutes",
      "conditionThreshold": {
        "filter": "metric.type=\"logging.googleapis.com/user/fraud_api_unauthorized_count\" AND resource.type=\"cloud_run_revision\"",
        "aggregations": [
          {
            "alignmentPeriod": "300s",
            "perSeriesAligner": "ALIGN_DELTA",
            "crossSeriesReducer": "REDUCE_SUM"
          }
        ],
        "comparison": "COMPARISON_GT",
        "thresholdValue": 10,
        "duration": "300s",
        "trigger": {
          "count": 1
        }
      }
    }
  ]
}
EOF

create_policy_if_missing \
  "Fraud API - Server Errors Detected" \
  "${POLICY_DIR}/fraud_api_server_errors.json"

create_policy_if_missing \
  "Fraud API - Decision Workflow Failures" \
  "${POLICY_DIR}/fraud_decision_failures.json"

create_policy_if_missing \
  "Fraud API - Unauthorized Request Spike" \
  "${POLICY_DIR}/fraud_api_unauthorized_spike.json"

echo
echo "Alert policies:"
gcloud monitoring policies list \
  --project="${PROJECT_ID}" \
  --filter="displayName:(\"Fraud API - Server Errors Detected\" OR \"Fraud API - Decision Workflow Failures\" OR \"Fraud API - Unauthorized Request Spike\")" \
  --format="table(name,displayName,enabled)"

echo
echo "Alert policy setup completed."