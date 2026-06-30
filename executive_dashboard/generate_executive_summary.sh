#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_semantic" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

echo "========================================"
echo "Executive Portfolio Summary"
echo "========================================"

echo
echo "1. Platform KPI Snapshot"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   raw_transaction_count,
   fraud_prediction_count,
   agent_decision_count,
   fraud_case_count,
   human_review_count,
   action_event_count,
   executive_readiness_status
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_platform_kpis\`"

echo
echo "2. Fraud Operations Summary"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   final_action,
   decision_count,
   case_count,
   action_event_count,
   latest_decision_at,
   latest_case_update_at
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_fraud_operations_summary\`
 ORDER BY final_action"

echo
echo "3. AI Governance Summary"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   governance_area,
   latest_status,
   health_score,
   evidence_summary
 FROM \`${PROJECT_ID}.fraud_semantic.v_executive_ai_governance_summary\`
 ORDER BY governance_area"

echo
echo "========================================"
echo "Executive portfolio summary generated successfully."
echo "========================================"