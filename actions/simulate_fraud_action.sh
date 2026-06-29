#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
TOPIC_ID="agent-events-topic"
CREATED_BY="week19-action-layer-simulation"

echo "========================================"
echo "Week 19 Fraud Action Simulation"
echo "========================================"

echo
echo "1. Fetching latest fraud decision"

bq query \
  --quiet \
  --use_legacy_sql=false \
  --format=json \
"SELECT
   COALESCE(decision_id, '') AS decision_id,
   COALESCE(transaction_id, '') AS transaction_id,
   COALESCE(final_action, '') AS final_action,
   COALESCE(decision_confidence, '') AS decision_confidence,
   COALESCE(decision_status, '') AS decision_status,
   COALESCE(JSON_VALUE(governance_review_json, '$.governance_status'), 'PASSED') AS governance_status
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`
 ORDER BY created_at DESC
 LIMIT 1" > /tmp/week19_latest_decision.json

ROW_COUNT=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(len(rows))
PY
)

if [[ "${ROW_COUNT}" -lt 1 ]]; then
  echo "ERROR: No decision found in fraud_audit.agent_decisions."
  exit 1
fi

DECISION_ID=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_id", ""))
PY
)

TRANSACTION_ID=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("transaction_id", ""))
PY
)

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("final_action", ""))
PY
)

DECISION_CONFIDENCE=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_confidence", ""))
PY
)

DECISION_STATUS=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_status", ""))
PY
)

GOVERNANCE_STATUS=$(python - <<'PY'
import json
with open("/tmp/week19_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("governance_status", ""))
PY
)

echo "Decision ID: ${DECISION_ID}"
echo "Transaction ID: ${TRANSACTION_ID}"
echo "Final action: ${FINAL_ACTION}"
echo "Decision confidence: ${DECISION_CONFIDENCE}"
echo "Decision status: ${DECISION_STATUS}"
echo "Governance status: ${GOVERNANCE_STATUS}"

echo
echo "2. Deriving downstream action"

case "${FINAL_ACTION}" in
  "BLOCK")
    ACTION_TYPE="BLOCK_TRANSACTION"
    TARGET_SYSTEM="Core Banking Fraud Controls"
    PRIORITY="P1"
    ASSIGNED_QUEUE="FRAUD_OPS_HIGH_RISK"
    ;;
  "VERIFY")
    ACTION_TYPE="STEP_UP_VERIFICATION"
    TARGET_SYSTEM="Customer Verification Workflow"
    PRIORITY="P2"
    ASSIGNED_QUEUE="FRAUD_OPS_REVIEW"
    ;;
  "ALLOW")
    ACTION_TYPE="LOG_ONLY"
    TARGET_SYSTEM="Fraud Monitoring Ledger"
    PRIORITY="P4"
    ASSIGNED_QUEUE="FRAUD_OPS_MONITORING"
    ;;
  *)
    ACTION_TYPE="MANUAL_REVIEW"
    TARGET_SYSTEM="Fraud Analyst Queue"
    PRIORITY="P3"
    ASSIGNED_QUEUE="FRAUD_OPS_REVIEW"
    ;;
esac

CASE_ID="CASE-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
ACTION_EVENT_ID="ACT-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
EVENT_TYPE="FRAUD_ACTION_CREATED"
ACTION_STATUS="SIMULATED"

echo "Case ID: ${CASE_ID}"
echo "Action event ID: ${ACTION_EVENT_ID}"
echo "Action type: ${ACTION_TYPE}"
echo "Target system: ${TARGET_SYSTEM}"
echo "Assigned queue: ${ASSIGNED_QUEUE}"

echo
echo "3. Creating fraud case audit record"

bq query --use_legacy_sql=false <<SQL
INSERT INTO \`${PROJECT_ID}.fraud_audit.fraud_cases\`
(
  case_id,
  decision_id,
  transaction_id,
  final_action,
  case_status,
  priority,
  assigned_queue,
  case_summary,
  created_at,
  updated_at,
  created_by
)
VALUES
(
  '${CASE_ID}',
  '${DECISION_ID}',
  '${TRANSACTION_ID}',
  '${FINAL_ACTION}',
  'OPEN',
  '${PRIORITY}',
  '${ASSIGNED_QUEUE}',
  'Case created from agentic fraud decision ${DECISION_ID} with action ${FINAL_ACTION}.',
  CURRENT_TIMESTAMP(),
  CURRENT_TIMESTAMP(),
  '${CREATED_BY}'
);
SQL

echo "Fraud case inserted."

echo
echo "4. Publishing downstream action event to Pub/Sub"

EVENT_MESSAGE=$(cat <<EOF
{
  "event_type": "${EVENT_TYPE}",
  "action_event_id": "${ACTION_EVENT_ID}",
  "case_id": "${CASE_ID}",
  "decision_id": "${DECISION_ID}",
  "transaction_id": "${TRANSACTION_ID}",
  "final_action": "${FINAL_ACTION}",
  "action_type": "${ACTION_TYPE}",
  "action_status": "${ACTION_STATUS}",
  "target_system": "${TARGET_SYSTEM}",
  "priority": "${PRIORITY}",
  "assigned_queue": "${ASSIGNED_QUEUE}",
  "created_by": "${CREATED_BY}"
}
EOF
)

gcloud pubsub topics publish "${TOPIC_ID}" \
  --project="${PROJECT_ID}" \
  --message="${EVENT_MESSAGE}"

echo "Action event published to Pub/Sub topic: ${TOPIC_ID}"

echo
echo "5. Creating action event audit record"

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
    '${CASE_ID}' AS case_id,
    '${ACTION_TYPE}' AS action_type,
    '${TARGET_SYSTEM}' AS target_system,
    '${PRIORITY}' AS priority,
    '${ASSIGNED_QUEUE}' AS assigned_queue,
    '${DECISION_CONFIDENCE}' AS decision_confidence
  )),
  TRUE,
  '${TOPIC_ID}',
  '${GOVERNANCE_STATUS}',
  CURRENT_TIMESTAMP(),
  '${CREATED_BY}'
);
SQL

echo "Action event audit record inserted."

echo
echo "6. Latest action layer records"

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
 LIMIT 5"

bq query --use_legacy_sql=false \
"SELECT
   action_event_id,
   case_id,
   event_type,
   final_action,
   action_type,
   action_status,
   target_system,
   published_to_pubsub,
   created_at
 FROM \`${PROJECT_ID}.fraud_audit.action_events\`
 ORDER BY created_at DESC
 LIMIT 5"

echo
echo "========================================"
echo "Week 19 fraud action simulation completed successfully."
echo "========================================"