#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
TOPIC_ID="agent-events-topic"

echo "========================================"
echo "Week 19 Action Layer Validation"
echo "========================================"

echo
echo "1. BigQuery table validation"

bq show "${PROJECT_ID}:fraud_audit.fraud_cases" >/dev/null
echo "fraud_cases table found."

bq show "${PROJECT_ID}:fraud_audit.action_events" >/dev/null
echo "action_events table found."

echo
echo "2. Pub/Sub action topic validation"

gcloud pubsub topics describe "${TOPIC_ID}" \
  --project="${PROJECT_ID}" \
  --format="yaml(name)"

echo
echo "3. Fraud case count validation"

CASE_COUNT=$(bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS case_count
 FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`" | tail -n +2)

echo "Fraud case count: ${CASE_COUNT}"

if [[ "${CASE_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 fraud case."
  exit 1
fi

echo
echo "4. Action event count validation"

ACTION_EVENT_COUNT=$(bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS action_event_count
 FROM \`${PROJECT_ID}.fraud_audit.action_events\`" | tail -n +2)

echo "Action event count: ${ACTION_EVENT_COUNT}"

if [[ "${ACTION_EVENT_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 action event."
  exit 1
fi

echo
echo "5. Latest action event validation"

bq query --use_legacy_sql=false \
"SELECT
   action_event_id,
   case_id,
   decision_id,
   transaction_id,
   event_type,
   final_action,
   action_type,
   action_status,
   target_system,
   published_to_pubsub,
   created_at
 FROM \`${PROJECT_ID}.fraud_audit.action_events\`
 ORDER BY created_at DESC
 LIMIT 1"

echo
echo "6. Latest fraud case validation"

bq query --use_legacy_sql=false \
"SELECT
   case_id,
   decision_id,
   transaction_id,
   final_action,
   case_status,
   priority,
   assigned_queue,
   created_at
 FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`
 ORDER BY created_at DESC
 LIMIT 1"

echo
echo "========================================"
echo "Week 19 action layer validation completed successfully."
echo "========================================"