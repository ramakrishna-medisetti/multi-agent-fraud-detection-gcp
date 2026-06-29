#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_audit" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

echo "========================================"
echo "Week 23 Agent Safety Controls Validation"
echo "========================================"

echo
echo "1. BigQuery table validation"

bq show "${PROJECT_ID}:fraud_audit.agent_evaluation_results" >/dev/null
echo "agent_evaluation_results table found."

bq show "${PROJECT_ID}:fraud_audit.agent_safety_checks" >/dev/null
echo "agent_safety_checks table found."

echo
echo "2. Agent evaluation count validation"

EVALUATION_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS evaluation_count
 FROM \`${PROJECT_ID}.fraud_audit.agent_evaluation_results\`" | tail -n +2)

echo "Agent evaluation count: ${EVALUATION_COUNT}"

if [[ "${EVALUATION_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 agent evaluation record."
  exit 1
fi

echo
echo "3. Agent safety check count validation"

SAFETY_CHECK_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS safety_check_count
 FROM \`${PROJECT_ID}.fraud_audit.agent_safety_checks\`" | tail -n +2)

echo "Agent safety check count: ${SAFETY_CHECK_COUNT}"

if [[ "${SAFETY_CHECK_COUNT}" -lt 6 ]]; then
  echo "ERROR: Expected at least 6 safety check records."
  exit 1
fi

echo
echo "4. Latest evaluation status validation"

LATEST_STATUS=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT evaluation_status
 FROM \`${PROJECT_ID}.fraud_audit.agent_evaluation_results\`
 ORDER BY evaluated_at DESC
 LIMIT 1" | tail -n +2)

echo "Latest evaluation status: ${LATEST_STATUS}"

if [[ "${LATEST_STATUS}" != "PASSED" && "${LATEST_STATUS}" != "WARN" ]]; then
  echo "ERROR: Latest evaluation status must be PASSED or WARN."
  exit 1
fi

echo
echo "5. Failed critical safety check validation"

FAILED_CRITICAL_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS failed_critical_count
 FROM \`${PROJECT_ID}.fraud_audit.agent_safety_checks\`
 WHERE severity = 'CRITICAL'
   AND check_status = 'FAILED'" | tail -n +2)

echo "Failed critical safety checks: ${FAILED_CRITICAL_COUNT}"

if [[ "${FAILED_CRITICAL_COUNT}" -gt 0 ]]; then
  echo "ERROR: Critical agent safety checks failed."
  exit 1
fi

echo
echo "6. Latest agent evaluation result"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   evaluation_id,
   decision_id,
   transaction_id,
   final_action,
   evaluation_status,
   evaluation_score,
   evaluation_summary,
   evaluated_at
 FROM \`${PROJECT_ID}.fraud_audit.agent_evaluation_results\`
 ORDER BY evaluated_at DESC
 LIMIT 1"

echo
echo "7. Latest safety checks"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   check_name,
   check_status,
   severity,
   control_category,
   issue_summary,
   checked_at
 FROM \`${PROJECT_ID}.fraud_audit.agent_safety_checks\`
 ORDER BY checked_at DESC
 LIMIT 6"

echo
echo "========================================"
echo "Week 23 agent safety controls validation completed successfully."
echo "========================================"


