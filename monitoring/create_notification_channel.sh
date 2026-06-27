#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
TOPIC_NAME="fraud-alerts-topic"
SUBSCRIPTION_NAME="fraud-alerts-subscription"
CHANNEL_DISPLAY_NAME="Fraud API PubSub Alerts Channel"
CHANNEL_FILE="monitoring/notification_channels/fraud_pubsub_notification_channel.json"

cd "$(dirname "$0")/.."

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Enabling Pub/Sub and Monitoring APIs..."
gcloud services enable \
  pubsub.googleapis.com \
  monitoring.googleapis.com \
  --project="${PROJECT_ID}"

PROJECT_NUMBER=$(gcloud projects describe "${PROJECT_ID}" \
  --format="value(projectNumber)")

MONITORING_NOTIFICATION_SA="service-${PROJECT_NUMBER}@gcp-sa-monitoring-notification.iam.gserviceaccount.com"

echo "Monitoring notification service account: ${MONITORING_NOTIFICATION_SA}"

echo
echo "Ensuring Monitoring notification service agent exists..."
gcloud beta services identity create \
  --service=monitoring.googleapis.com \
  --project="${PROJECT_ID}" >/dev/null 2>&1 || true

echo "Waiting briefly for service identity propagation..."
sleep 30

echo
echo "Ensuring Pub/Sub topic exists..."
gcloud pubsub topics describe "${TOPIC_NAME}" \
  --project="${PROJECT_ID}" >/dev/null 2>&1 || \
gcloud pubsub topics create "${TOPIC_NAME}" \
  --project="${PROJECT_ID}"

echo
echo "Ensuring Pub/Sub subscription exists..."
gcloud pubsub subscriptions describe "${SUBSCRIPTION_NAME}" \
  --project="${PROJECT_ID}" >/dev/null 2>&1 || \
gcloud pubsub subscriptions create "${SUBSCRIPTION_NAME}" \
  --project="${PROJECT_ID}" \
  --topic="${TOPIC_NAME}"

echo
echo "Granting Pub/Sub Publisher to Monitoring notification service account..."

IAM_GRANTED="false"

for ATTEMPT in 1 2 3 4 5 6
do
  echo "IAM grant attempt ${ATTEMPT}..."

  if gcloud pubsub topics add-iam-policy-binding "${TOPIC_NAME}" \
    --project="${PROJECT_ID}" \
    --member="serviceAccount:${MONITORING_NOTIFICATION_SA}" \
    --role="roles/pubsub.publisher" >/dev/null 2>&1; then

    IAM_GRANTED="true"
    echo "Pub/Sub Publisher role granted."
    break
  fi

  echo "IAM grant not ready yet. Waiting 20 seconds..."
  sleep 20
done

if [[ "${IAM_GRANTED}" != "true" ]]; then
  echo "ERROR: Could not grant Pub/Sub Publisher to ${MONITORING_NOTIFICATION_SA}"
  echo "The Monitoring service identity may still be propagating. Re-run this script after a few minutes."
  exit 1
fi

echo
echo "Generating notification channel JSON..."
mkdir -p "$(dirname "${CHANNEL_FILE}")"

cat > "${CHANNEL_FILE}" <<EOF
{
  "type": "pubsub",
  "displayName": "${CHANNEL_DISPLAY_NAME}",
  "description": "Pub/Sub notification channel for Agentic Fraud API alerts.",
  "enabled": true,
  "labels": {
    "topic": "projects/${PROJECT_ID}/topics/${TOPIC_NAME}"
  }
}
EOF

echo
echo "Checking for existing notification channel..."
EXISTING_CHANNEL=$(gcloud beta monitoring channels list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${CHANNEL_DISPLAY_NAME}\"" \
  --format="value(name)" | head -n 1 || true)

if [[ -n "${EXISTING_CHANNEL}" ]]; then
  echo "Notification channel already exists: ${EXISTING_CHANNEL}"
else
  echo "Creating Pub/Sub notification channel..."
  gcloud beta monitoring channels create \
    --project="${PROJECT_ID}" \
    --channel-content-from-file="${CHANNEL_FILE}"
fi

echo
echo "Notification channels:"
gcloud beta monitoring channels list \
  --project="${PROJECT_ID}" \
  --filter="displayName=\"${CHANNEL_DISPLAY_NAME}\"" \
  --format="table(name,displayName,type,enabled)"

echo
echo "Pub/Sub notification channel setup completed."