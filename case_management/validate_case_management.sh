#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
TOPIC_ID="agent-events-topic"

echo "========================================"
echo "Week 20 Case Management Validation"
echo "========================================"

echo
echo "1. BigQuery table validation"

bq show "${PROJECT_ID}:fraud_audit.fraud_case_reviews" >/dev/null
echo "fraud_case_reviews table found."

bq show "${PROJECT_ID}:fraud_audit.fraud_case_status_history" >/dev/null
echo "fraud_case_status_history table found."

echo
echo "2. Pub/Sub event topic validation"

gcloud pubsub topics describe "${TOPIC_ID}" \
  --project="${PROJECT_ID}" \
  --format="yaml(name)"

echo
echo "3. Human review count validation"

REVIEW_COUNT=$(bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS review_count
 FROM \`${PROJECT_ID}.fraud_audit.fraud_case_reviews\`" | tail -n +2)

echo "Human review count: ${REVIEW_COUNT}"

if [[ "${REVIEW_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 human review record."
  exit 1
fi

echo
echo "4. Status history count validation"

STATUS_HISTORY_COUNT=$(bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS status_history_count
 FROM \`${PROJECT_ID}.fraud_audit.fraud_case_status_history\`" | tail -n +2)

echo "Status history count: ${STATUS_HISTORY_COUNT}"

if [[ "${STATUS_HISTORY_COUNT}" -lt 2 ]]; then
  echo "ERROR: Expected at least 2 status history records."
  exit 1
fi

echo
echo "5. Latest human review validation"

bq query --use_legacy_sql=false \
"SELECT
   review_id,
   case_id,
   reviewer_id,
   review_outcome,
   recommended_next_action,
   previous_case_status,
   new_case_status,
   reviewed_at
 FROM \`${PROJECT_ID}.fraud_audit.fraud_case_reviews\`
 ORDER BY reviewed_at DESC
 LIMIT 1"

echo
echo "6. Latest case status validation"

bq query --use_legacy_sql=false \
"SELECT
   case_id,
   decision_id,
   transaction_id,
   final_action,
   case_status,
   priority,
   assigned_queue,
   updated_at
 FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`
 ORDER BY updated_at DESC
 LIMIT 1"

echo
echo "7. Human review action event validation"

bq query --use_legacy_sql=false \
"SELECT
   action_event_id,
   case_id,
   event_type,
   action_type,
   action_status,
   target_system,
   governance_status,
   published_to_pubsub,
   created_at
 FROM \`${PROJECT_ID}.fraud_audit.action_events\`
 WHERE event_type = 'HUMAN_REVIEW_COMPLETED'
 ORDER BY created_at DESC
 LIMIT 1"

echo
echo "========================================"
echo "Week 20 case management validation completed successfully."
echo "========================================"