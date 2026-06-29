#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
TOPIC_ID="agent-events-topic"
CREATED_BY="week20-human-review-simulation"
REVIEWER_ID="fraud-analyst-001"

echo "========================================"
echo "Week 20 Human Review Simulation"
echo "========================================"

echo
echo "1. Fetching latest fraud case"

bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=json \
"SELECT
   case_id,
   decision_id,
   transaction_id,
   final_action,
   case_status,
   priority,
   assigned_queue
 FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`
 ORDER BY created_at DESC
 LIMIT 1" > /tmp/week20_latest_case.json

ROW_COUNT=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(len(rows))
PY
)

if [[ "${ROW_COUNT}" -lt 1 ]]; then
  echo "ERROR: No fraud case found. Run Week 19 action simulation first."
  exit 1
fi

CASE_ID=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("case_id", ""))
PY
)

DECISION_ID=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_id", ""))
PY
)

TRANSACTION_ID=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("transaction_id", ""))
PY
)

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("final_action", ""))
PY
)

PREVIOUS_CASE_STATUS=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("case_status", ""))
PY
)

PRIORITY=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("priority", ""))
PY
)

ASSIGNED_QUEUE=$(python - <<'PY'
import json
with open("/tmp/week20_latest_case.json") as f:
    rows = json.load(f)
print(rows[0].get("assigned_queue", ""))
PY
)

echo "Case ID: ${CASE_ID}"
echo "Decision ID: ${DECISION_ID}"
echo "Transaction ID: ${TRANSACTION_ID}"
echo "Final action: ${FINAL_ACTION}"
echo "Previous case status: ${PREVIOUS_CASE_STATUS}"
echo "Priority: ${PRIORITY}"
echo "Assigned queue: ${ASSIGNED_QUEUE}"

echo
echo "2. Deriving human review outcome"

case "${FINAL_ACTION}" in
  "BLOCK")
    REVIEW_OUTCOME="CONFIRMED_FRAUD"
    RECOMMENDED_NEXT_ACTION="APPROVE_BLOCK_AND_ESCALATE"
    REVIEWER_NOTES="Human analyst confirmed high-risk fraud pattern and approved transaction block escalation."
    ;;
  "VERIFY")
    REVIEW_OUTCOME="NEEDS_CUSTOMER_VERIFICATION"
    RECOMMENDED_NEXT_ACTION="TRIGGER_STEP_UP_VERIFICATION"
    REVIEWER_NOTES="Human analyst recommends customer verification before final disposition."
    ;;
  "ALLOW")
    REVIEW_OUTCOME="NO_FRAUD_CONFIRMED"
    RECOMMENDED_NEXT_ACTION="KEEP_TRANSACTION_ALLOWED"
    REVIEWER_NOTES="Human analyst did not find sufficient fraud indicators."
    ;;
  *)
    REVIEW_OUTCOME="MANUAL_INVESTIGATION_REQUIRED"
    RECOMMENDED_NEXT_ACTION="KEEP_CASE_IN_REVIEW"
    REVIEWER_NOTES="Human analyst requires further investigation."
    ;;
esac

REVIEW_ID="REV-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
HISTORY_ID_1="HIST-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
HISTORY_ID_2="HIST-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
ACTION_EVENT_ID="ACT-HR-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"

IN_REVIEW_STATUS="IN_REVIEW"
FINAL_CASE_STATUS="REVIEW_COMPLETED"
EVENT_TYPE="HUMAN_REVIEW_COMPLETED"
ACTION_TYPE="HUMAN_REVIEW_DECISION"
ACTION_STATUS="APPROVED"
TARGET_SYSTEM="Fraud Analyst Workbench"

echo "Review ID: ${REVIEW_ID}"
echo "Review outcome: ${REVIEW_OUTCOME}"
echo "Recommended next action: ${RECOMMENDED_NEXT_ACTION}"

echo
echo "3. Moving case to IN_REVIEW"

bq query --use_legacy_sql=false <<SQL
INSERT INTO \`${PROJECT_ID}.fraud_audit.fraud_case_status_history\`
(
  history_id,
  case_id,
  decision_id,
  old_status,
  new_status,
  status_reason,
  changed_by,
  changed_at
)
VALUES
(
  '${HISTORY_ID_1}',
  '${CASE_ID}',
  '${DECISION_ID}',
  '${PREVIOUS_CASE_STATUS}',
  '${IN_REVIEW_STATUS}',
  'Case picked up by human fraud analyst for review.',
  '${CREATED_BY}',
  CURRENT_TIMESTAMP()
);
SQL

bq query --use_legacy_sql=false <<SQL
UPDATE \`${PROJECT_ID}.fraud_audit.fraud_cases\`
SET
  case_status = '${IN_REVIEW_STATUS}',
  updated_at = CURRENT_TIMESTAMP()
WHERE case_id = '${CASE_ID}';
SQL

echo "Case moved to IN_REVIEW."

echo
echo "4. Recording human review outcome"

bq query --use_legacy_sql=false <<SQL
INSERT INTO \`${PROJECT_ID}.fraud_audit.fraud_case_reviews\`
(
  review_id,
  case_id,
  decision_id,
  transaction_id,
  reviewer_id,
  review_outcome,
  reviewer_notes,
  recommended_next_action,
  previous_case_status,
  new_case_status,
  reviewed_at,
  created_by
)
VALUES
(
  '${REVIEW_ID}',
  '${CASE_ID}',
  '${DECISION_ID}',
  '${TRANSACTION_ID}',
  '${REVIEWER_ID}',
  '${REVIEW_OUTCOME}',
  '${REVIEWER_NOTES}',
  '${RECOMMENDED_NEXT_ACTION}',
  '${IN_REVIEW_STATUS}',
  '${FINAL_CASE_STATUS}',
  CURRENT_TIMESTAMP(),
  '${CREATED_BY}'
);
SQL

echo "Human review record inserted."

echo
echo "5. Moving case to REVIEW_COMPLETED"

bq query --use_legacy_sql=false <<SQL
UPDATE \`${PROJECT_ID}.fraud_audit.fraud_cases\`
SET
  case_status = '${FINAL_CASE_STATUS}',
  updated_at = CURRENT_TIMESTAMP()
WHERE case_id = '${CASE_ID}';
SQL

bq query --use_legacy_sql=false <<SQL
INSERT INTO \`${PROJECT_ID}.fraud_audit.fraud_case_status_history\`
(
  history_id,
  case_id,
  decision_id,
  old_status,
  new_status,
  status_reason,
  changed_by,
  changed_at
)
VALUES
(
  '${HISTORY_ID_2}',
  '${CASE_ID}',
  '${DECISION_ID}',
  '${IN_REVIEW_STATUS}',
  '${FINAL_CASE_STATUS}',
  'Human review completed with outcome ${REVIEW_OUTCOME}.',
  '${CREATED_BY}',
  CURRENT_TIMESTAMP()
);
SQL

echo "Case moved to REVIEW_COMPLETED."

echo
echo "6. Publishing human review completion event"

EVENT_MESSAGE=$(cat <<EOF
{
  "event_type": "${EVENT_TYPE}",
  "action_event_id": "${ACTION_EVENT_ID}",
  "case_id": "${CASE_ID}",
  "decision_id": "${DECISION_ID}",
  "transaction_id": "${TRANSACTION_ID}",
  "final_action": "${FINAL_ACTION}",
  "review_id": "${REVIEW_ID}",
  "reviewer_id": "${REVIEWER_ID}",
  "review_outcome": "${REVIEW_OUTCOME}",
  "recommended_next_action": "${RECOMMENDED_NEXT_ACTION}",
  "case_status": "${FINAL_CASE_STATUS}",
  "created_by": "${CREATED_BY}"
}
EOF
)

gcloud pubsub topics publish "${TOPIC_ID}" \
  --project="${PROJECT_ID}" \
  --message="${EVENT_MESSAGE}"

echo "Human review completion event published."

echo
echo "7. Recording human review action event"

bq query --use_legacy_sql=false <<SQL
INSERT INTO \`${PROJECT_ID}.fraud_audit.action_events\`
(
  action_event_id,
  case_id,
  decision_id,
  transaction_id,
  event_type,
  final_action,
  action_type,
  action_status,
  target_system,
  action_payload,
  published_to_pubsub,
  pubsub_topic,
  governance_status,
  created_at,
  created_by
)
VALUES
(
  '${ACTION_EVENT_ID}',
  '${CASE_ID}',
  '${DECISION_ID}',
  '${TRANSACTION_ID}',
  '${EVENT_TYPE}',
  '${FINAL_ACTION}',
  '${ACTION_TYPE}',
  '${ACTION_STATUS}',
  '${TARGET_SYSTEM}',
  TO_JSON(STRUCT(
    '${REVIEW_ID}' AS review_id,
    '${REVIEWER_ID}' AS reviewer_id,
    '${REVIEW_OUTCOME}' AS review_outcome,
    '${RECOMMENDED_NEXT_ACTION}' AS recommended_next_action,
    '${FINAL_CASE_STATUS}' AS case_status
  )),
  TRUE,
  '${TOPIC_ID}',
  'HUMAN_REVIEWED',
  CURRENT_TIMESTAMP(),
  '${CREATED_BY}'
);
SQL

echo "Human review action event inserted."

echo
echo "8. Latest human review records"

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
 LIMIT 5"

bq query --use_legacy_sql=false \
"SELECT
   case_id,
   final_action,
   case_status,
   priority,
   assigned_queue,
   updated_at
 FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`
 WHERE case_id = '${CASE_ID}'"

echo
echo "========================================"
echo "Week 20 human review simulation completed successfully."
echo "========================================"