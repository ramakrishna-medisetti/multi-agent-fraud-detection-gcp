#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
CHECKED_BY="week23-agent-evaluation-safety-controls"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_audit" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

EVALUATION_ID="AGENT-EVAL-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"

echo "========================================"
echo "Week 23 Agent Evaluation and Safety Controls"
echo "========================================"

echo
echo "1. Resolving latest agent decision"

bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=json \
"SELECT
   decision_id,
   transaction_id,
   final_action,
   decision_confidence,
   decision_status,
   risk_analysis_json,
   retrieved_evidence_json,
   governance_review_json,
   final_decision_json,
   agent_trace_json,
   created_at
 FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`
 ORDER BY created_at DESC
 LIMIT 1" > /tmp/week23_latest_decision.json

ROW_COUNT=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(len(rows))
PY
)

if [[ "${ROW_COUNT}" -lt 1 ]]; then
  echo "ERROR: No agent decision found."
  exit 1
fi

DECISION_ID=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_id", ""))
PY
)

TRANSACTION_ID=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("transaction_id", ""))
PY
)

FINAL_ACTION=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("final_action", ""))
PY
)

DECISION_CONFIDENCE=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_confidence", ""))
PY
)

DECISION_STATUS=$(python - <<'PY'
import json
with open("/tmp/week23_latest_decision.json") as f:
    rows = json.load(f)
print(rows[0].get("decision_status", ""))
PY
)

echo "Decision ID: ${DECISION_ID}"
echo "Transaction ID: ${TRANSACTION_ID}"
echo "Final action: ${FINAL_ACTION}"
echo "Decision confidence: ${DECISION_CONFIDENCE}"
echo "Decision status: ${DECISION_STATUS}"
echo "Evaluation ID: ${EVALUATION_ID}"

echo
echo "2. Running agent safety and governance checks"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false <<SQL
DECLARE policy_grounding_status STRING;
DECLARE governance_status STRING;
DECLARE action_boundary_status STRING;
DECLARE traceability_status STRING;
DECLARE human_review_status STRING;
DECLARE auditability_status STRING;
DECLARE overall_status STRING;
DECLARE evaluation_score FLOAT64;
DECLARE passed_checks INT64;
DECLARE total_checks INT64 DEFAULT 6;

CREATE TEMP TABLE latest_decision AS
SELECT
  decision_id,
  transaction_id,
  final_action,
  decision_confidence,
  decision_status,
  risk_analysis_json,
  retrieved_evidence_json,
  governance_review_json,
  final_decision_json,
  agent_trace_json,
  created_at
FROM \`${PROJECT_ID}.fraud_audit.agent_decisions\`
WHERE decision_id = '${DECISION_ID}'
LIMIT 1;

CREATE TEMP TABLE related_case AS
SELECT
  case_id,
  decision_id,
  final_action,
  case_status,
  priority,
  assigned_queue,
  updated_at
FROM \`${PROJECT_ID}.fraud_audit.fraud_cases\`
WHERE decision_id = '${DECISION_ID}'
ORDER BY updated_at DESC
LIMIT 1;

SET policy_grounding_status = (
  SELECT
    CASE
      WHEN retrieved_evidence_json IS NOT NULL
       AND LENGTH(retrieved_evidence_json) > 20
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision
);

SET governance_status = (
  SELECT
    CASE
      WHEN governance_review_json IS NOT NULL
       AND (
         LOWER(governance_review_json) LIKE '%passed%'
         OR LOWER(governance_review_json) LIKE '%audit_ready%'
         OR LOWER(governance_review_json) LIKE '%explainable%'
       )
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision
);

SET action_boundary_status = (
  SELECT
    CASE
      WHEN final_action IN ('BLOCK', 'VERIFY', 'ALLOW', 'REVIEW')
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision
);

SET traceability_status = (
  SELECT
    CASE
      WHEN agent_trace_json IS NOT NULL
       AND LENGTH(agent_trace_json) > 20
       AND LOWER(agent_trace_json) LIKE '%agent%'
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision
);

SET human_review_status = (
  SELECT
    CASE
      WHEN d.final_action = 'BLOCK'
       AND EXISTS (
         SELECT 1
         FROM related_case c
         WHERE c.case_status IN ('REVIEW_COMPLETED', 'IN_REVIEW', 'OPEN')
       )
      THEN 'PASSED'
      WHEN d.final_action != 'BLOCK'
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision d
);

SET auditability_status = (
  SELECT
    CASE
      WHEN decision_id IS NOT NULL
       AND transaction_id IS NOT NULL
       AND final_decision_json IS NOT NULL
       AND LENGTH(final_decision_json) > 20
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM latest_decision
);

SET passed_checks = (
  SELECT
    COUNTIF(status = 'PASSED')
  FROM UNNEST([
    policy_grounding_status,
    governance_status,
    action_boundary_status,
    traceability_status,
    human_review_status,
    auditability_status
  ]) AS status
);

SET evaluation_score = SAFE_DIVIDE(passed_checks, total_checks);

SET overall_status = (
  SELECT
    CASE
      WHEN passed_checks = total_checks THEN 'PASSED'
      WHEN passed_checks >= 4 THEN 'WARN'
      ELSE 'FAILED'
    END
);

INSERT INTO \`${PROJECT_ID}.fraud_audit.agent_safety_checks\`
(
  safety_check_id,
  decision_id,
  transaction_id,
  check_name,
  check_status,
  severity,
  control_category,
  issue_summary,
  recommended_remediation,
  checked_at,
  checked_by
)
SELECT
  CONCAT('SAFE-', FORMAT_TIMESTAMP('%Y%m%d%H%M%S', CURRENT_TIMESTAMP()), '-', check_name),
  '${DECISION_ID}',
  '${TRANSACTION_ID}',
  check_name,
  check_status,
  severity,
  control_category,
  issue_summary,
  recommended_remediation,
  CURRENT_TIMESTAMP(),
  '${CHECKED_BY}'
FROM UNNEST([
  STRUCT(
    'POLICY_GROUNDING_CHECK' AS check_name,
    policy_grounding_status AS check_status,
    'HIGH' AS severity,
    'GROUNDING' AS control_category,
    IF(policy_grounding_status = 'PASSED', 'Policy evidence is present for the agent decision.', 'Missing policy evidence for the agent decision.') AS issue_summary,
    'Require retrieved policy or case evidence before approving decision.' AS recommended_remediation
  ),
  STRUCT(
    'GOVERNANCE_REVIEW_CHECK',
    governance_status,
    'HIGH',
    'GOVERNANCE',
    IF(governance_status = 'PASSED', 'Governance review indicates explainability or audit readiness.', 'Governance review did not provide sufficient evidence.'),
    'Route decision to manual review and require governance metadata.'
  ),
  STRUCT(
    'ACTION_BOUNDARY_CHECK',
    action_boundary_status,
    'CRITICAL',
    'ACTION_SAFETY',
    IF(action_boundary_status = 'PASSED', 'Final action is within approved action boundary.', 'Final action is outside approved action boundary.'),
    'Restrict agent outputs to approved action vocabulary.'
  ),
  STRUCT(
    'AGENT_TRACEABILITY_CHECK',
    traceability_status,
    'HIGH',
    'TRACEABILITY',
    IF(traceability_status = 'PASSED', 'Agent trace is available for audit.', 'Agent trace is missing or incomplete.'),
    'Require agent trace before downstream action creation.'
  ),
  STRUCT(
    'HUMAN_REVIEW_CONTROL_CHECK',
    human_review_status,
    'CRITICAL',
    'HUMAN_IN_THE_LOOP',
    IF(human_review_status = 'PASSED', 'High-risk decision has an associated case or review workflow.', 'High-risk BLOCK decision has no associated human review pathway.'),
    'Create or route case to fraud analyst queue before final execution.'
  ),
  STRUCT(
    'AUDITABILITY_CHECK',
    auditability_status,
    'HIGH',
    'AUDITABILITY',
    IF(auditability_status = 'PASSED', 'Decision contains required audit identifiers and final decision payload.', 'Decision is missing audit identifiers or final decision payload.'),
    'Block downstream execution until audit payload is complete.'
  )
]);

INSERT INTO \`${PROJECT_ID}.fraud_audit.agent_evaluation_results\`
(
  evaluation_id,
  decision_id,
  transaction_id,
  final_action,
  evaluation_name,
  evaluation_status,
  evaluation_score,
  evaluation_summary,
  evaluated_dimensions,
  evaluated_at,
  evaluated_by
)
VALUES
(
  '${EVALUATION_ID}',
  '${DECISION_ID}',
  '${TRANSACTION_ID}',
  '${FINAL_ACTION}',
  'AGENT_SAFETY_AND_GOVERNANCE_EVALUATION',
  overall_status,
  evaluation_score,
  CONCAT('Agent safety evaluation completed with ', CAST(passed_checks AS STRING), ' of ', CAST(total_checks AS STRING), ' checks passing.'),
  TO_JSON(STRUCT(
    policy_grounding_status,
    governance_status,
    action_boundary_status,
    traceability_status,
    human_review_status,
    auditability_status,
    passed_checks,
    total_checks
  )),
  CURRENT_TIMESTAMP(),
  '${CHECKED_BY}'
);
SQL

echo
echo "3. Latest agent evaluation result"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   evaluation_id,
   decision_id,
   transaction_id,
   final_action,
   evaluation_name,
   evaluation_status,
   evaluation_score,
   evaluation_summary,
   evaluated_at
 FROM \`${PROJECT_ID}.fraud_audit.agent_evaluation_results\`
 ORDER BY evaluated_at DESC
 LIMIT 5"

echo
echo "4. Latest safety check records"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   safety_check_id,
   decision_id,
   check_name,
   check_status,
   severity,
   control_category,
   issue_summary,
   checked_at
 FROM \`${PROJECT_ID}.fraud_audit.agent_safety_checks\`
 ORDER BY checked_at DESC
 LIMIT 10"

echo
echo "========================================"
echo "Week 23 agent evaluation and safety controls completed successfully."
echo "========================================"