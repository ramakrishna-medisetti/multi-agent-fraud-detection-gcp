#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_semantic" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

echo "========================================"
echo "Week 24 Executive Dashboard Validation"
echo "========================================"

echo
echo "1. Executive view validation"

bq show "${PROJECT_ID}:fraud_semantic.v_executive_platform_kpis" >/dev/null
echo "v_executive_platform_kpis view found."

bq show "${PROJECT_ID}:fraud_semantic.v_executive_fraud_operations_summary" >/dev/null
echo "v_executive_fraud_operations_summary view found."

bq show "${PROJECT_ID}:fraud_semantic.v_executive_ai_governance_summary" >/dev/null
echo "v_executive_ai_governance_summary view found."

echo
echo "2. Platform KPI row validation"

KPI_ROW_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS row_count
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_platform_kpis\`" | tail -n +2 | tr -d '\r')

echo "Platform KPI row count: ${KPI_ROW_COUNT}"

if [[ "${KPI_ROW_COUNT}" -ne 1 ]]; then
  echo "ERROR: Expected exactly 1 platform KPI row."
  exit 1
fi

echo
echo "3. AI governance row validation"

GOVERNANCE_ROW_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS row_count
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_ai_governance_summary\`" | tail -n +2 | tr -d '\r')

echo "AI governance row count: ${GOVERNANCE_ROW_COUNT}"

if [[ "${GOVERNANCE_ROW_COUNT}" -lt 5 ]]; then
  echo "ERROR: Expected at least 5 AI governance rows."
  exit 1
fi

echo
echo "4. Executive readiness validation"

EXECUTIVE_READINESS_STATUS=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT executive_readiness_status
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_platform_kpis\`
 LIMIT 1" | tail -n +2 | tr -d '\r')

echo "Executive readiness status: ${EXECUTIVE_READINESS_STATUS}"

if [[ "${EXECUTIVE_READINESS_STATUS}" != "GREEN" && "${EXECUTIVE_READINESS_STATUS}" != "AMBER" ]]; then
  echo "ERROR: Executive readiness status must be GREEN or AMBER."
  exit 1
fi

echo
echo "5. Critical safety validation"

FAILED_CRITICAL_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT failed_critical_safety_check_count
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_platform_kpis\`
 LIMIT 1" | tail -n +2 | tr -d '\r')

echo "Failed critical safety checks: ${FAILED_CRITICAL_COUNT}"

if [[ "${FAILED_CRITICAL_COUNT}" -gt 0 ]]; then
  echo "ERROR: Failed critical safety checks found."
  exit 1
fi

echo
echo "6. Executive KPI snapshot"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   raw_transaction_count,
   fraud_prediction_count,
   agent_decision_count,
   fraud_case_count,
   human_review_count,
   action_event_count,
   current_active_model_count,
   current_model_governance_status,
   latest_drift_check_status,
   latest_agent_evaluation_status,
   executive_readiness_status
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_platform_kpis\`"

echo
echo "7. AI governance summary"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   governance_area,
   latest_status,
   health_score,
   evidence_summary,
   last_checked_at
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_ai_governance_summary\`
 ORDER BY governance_area"

echo
echo "========================================"
echo "Week 24 executive dashboard validation completed successfully."
echo "========================================"