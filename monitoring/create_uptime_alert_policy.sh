#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
UPTIME_NAME="Fraud API Gateway Health Uptime Check"
CHANNEL_DISPLAY_NAME="Fraud API PubSub Alerts Channel"
POLICY_DISPLAY_NAME="Fraud API Gateway - Uptime Check Failed"
POLICY_DIR="monitoring/alert_policies"
POLICY_FILE="${POLICY_DIR}/fraud_api_gateway_uptime_failed.json"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

mkdir -p "${POLICY_DIR}"

echo
echo "Finding uptime check..."
UPTIME_RESOURCE=$(gcloud monitoring uptime list-configs \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${UPTIME_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${UPTIME_RESOURCE}" ]]; then
  echo "ERROR: Uptime check not found: ${UPTIME_NAME}"
  echo "Run ./monitoring/create_uptime_check.sh first."
  exit 1
fi

CHECK_ID="${UPTIME_RESOURCE##*/}"

echo "Uptime resource: ${UPTIME_RESOURCE}"
echo "Check ID: ${CHECK_ID}"

echo
echo "Finding notification channel..."
CHANNEL_NAME=$(gcloud beta monitoring channels list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${CHANNEL_DISPLAY_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -z "${CHANNEL_NAME}" ]]; then
  echo "ERROR: Notification channel not found: ${CHANNEL_DISPLAY_NAME}"
  echo "Run ./monitoring/create_notification_channel.sh first."
  exit 1
fi

echo "Notification channel: ${CHANNEL_NAME}"

echo
echo "Generating uptime alert policy JSON..."
cat > "${POLICY_FILE}" <<EOF
{
  "displayName": "${POLICY_DISPLAY_NAME}",
  "enabled": true,
  "combiner": "OR",
  "notificationChannels": [
    "${CHANNEL_NAME}"
  ],
  "documentation": {
    "content": "API Gateway health uptime check failed. Check API Gateway, Cloud Run backend, recent deployments, Cloud Run logs, and Cloud Monitoring uptime status.",
    "mimeType": "text/markdown"
  },
  "conditions": [
    {
      "displayName": "API Gateway uptime check failed",
      "conditionThreshold": {
        "filter": "metric.type=\"monitoring.googleapis.com/uptime_check/check_passed\" AND metric.labels.check_id=\"${CHECK_ID}\" AND resource.type=\"uptime_url\"",
        "aggregations": [
          {
            "alignmentPeriod": "300s",
            "perSeriesAligner": "ALIGN_FRACTION_TRUE",
            "crossSeriesReducer": "REDUCE_MEAN",
            "groupByFields": [
              "metric.label.check_id"
            ]
          }
        ],
        "comparison": "COMPARISON_LT",
        "thresholdValue": 1,
        "duration": "300s",
        "trigger": {
          "count": 1
        }
      }
    }
  ]
}
EOF

echo
echo "Checking existing alert policy..."
EXISTING_POLICY=$(gcloud monitoring policies list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${POLICY_DISPLAY_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -n "${EXISTING_POLICY}" ]]; then
  echo "Alert policy already exists: ${EXISTING_POLICY}"
else
  echo "Creating uptime alert policy..."
  gcloud monitoring policies create \
    --project="${PROJECT_ID}" \
    --policy-from-file="${POLICY_FILE}"
fi

echo
echo "Uptime alert policy:"
gcloud monitoring policies list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${POLICY_DISPLAY_NAME}\"" \
  --format="table(name,displayName,enabled)"

echo
echo "Uptime alert policy setup completed."