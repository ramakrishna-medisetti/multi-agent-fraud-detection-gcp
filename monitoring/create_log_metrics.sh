#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
SERVICE_NAME="agentic-fraud-decision-api"

echo "Using project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo "Enabling Monitoring and Logging APIs..."
gcloud services enable \
  monitoring.googleapis.com \
  logging.googleapis.com \
  --project "${PROJECT_ID}"

create_metric_if_missing() {
  local metric_name="$1"
  local description="$2"
  local filter="$3"

  echo
  echo "Checking logs-based metric: ${metric_name}"

  if gcloud logging metrics describe "${metric_name}" \
    --project="${PROJECT_ID}" >/dev/null 2>&1; then
    echo "Metric already exists: ${metric_name}"
  else
    echo "Creating metric: ${metric_name}"
    gcloud logging metrics create "${metric_name}" \
      --project="${PROJECT_ID}" \
      --description="${description}" \
      --log-filter="${filter}"
  fi
}

create_metric_if_missing \
  "fraud_decision_completed_count" \
  "Count of completed fraud decision requests from structured application logs." \
  "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"${SERVICE_NAME}\" AND jsonPayload.message=\"fraud_decision_completed\""

create_metric_if_missing \
  "fraud_decision_failed_count" \
  "Count of failed fraud decision requests from structured application logs." \
  "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"${SERVICE_NAME}\" AND jsonPayload.message=\"fraud_decision_failed\""

create_metric_if_missing \
  "fraud_api_request_completed_count" \
  "Count of completed API requests from structured application logs." \
  "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"${SERVICE_NAME}\" AND jsonPayload.message=\"api_request_completed\""

create_metric_if_missing \
  "fraud_api_unauthorized_count" \
  "Count of unauthorized or forbidden API requests at Cloud Run request log level." \
  "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"${SERVICE_NAME}\" AND httpRequest.status>=400 AND httpRequest.status<500"

create_metric_if_missing \
  "fraud_api_server_error_count" \
  "Count of server-side API errors at Cloud Run request log level." \
  "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"${SERVICE_NAME}\" AND httpRequest.status>=500"

echo
echo "Logs-based metrics:"
gcloud logging metrics list \
  --project="${PROJECT_ID}" \
  --filter="name:(fraud_decision_completed_count OR fraud_decision_failed_count OR fraud_api_request_completed_count OR fraud_api_unauthorized_count OR fraud_api_server_error_count)" \
  --format="table(name,description)"

echo
echo "Log metrics setup completed."