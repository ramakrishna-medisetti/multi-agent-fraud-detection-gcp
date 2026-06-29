#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
MODEL_NAME="fraud_logistic_regression_model"
BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_ml" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

echo "========================================"
echo "Week 21 Model Governance Validation"
echo "========================================"

echo
echo "1. BigQuery model validation"

bq show --model "${PROJECT_ID}:fraud_ml.${MODEL_NAME}" >/dev/null
echo "Model found: ${PROJECT_ID}.fraud_ml.${MODEL_NAME}"

echo
echo "2. Governance table validation"

bq show "${PROJECT_ID}:fraud_ml.model_registry" >/dev/null
echo "model_registry table found."

bq show "${PROJECT_ID}:fraud_ml.model_evaluation_history" >/dev/null
echo "model_evaluation_history table found."

bq show "${PROJECT_ID}:fraud_audit.model_governance_checks" >/dev/null
echo "model_governance_checks table found."

echo
echo "3. Current model registry validation"

CURRENT_MODEL_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS current_model_count
 FROM \`${PROJECT_ID}.fraud_ml.model_registry\`
 WHERE model_name = '${MODEL_NAME}'
   AND is_current = TRUE
   AND model_status = 'ACTIVE'" | tail -n +2)

echo "Current active model count: ${CURRENT_MODEL_COUNT}"

if [[ "${CURRENT_MODEL_COUNT}" -ne 1 ]]; then
  echo "ERROR: Expected exactly 1 current ACTIVE model."
  exit 1
fi

echo
echo "4. Evaluation history validation"

EVALUATION_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS evaluation_count
 FROM \`${PROJECT_ID}.fraud_ml.model_evaluation_history\`
 WHERE model_name = '${MODEL_NAME}'" | tail -n +2)

echo "Evaluation count: ${EVALUATION_COUNT}"

if [[ "${EVALUATION_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 model evaluation record."
  exit 1
fi

echo
echo "5. Governance check validation"

GOVERNANCE_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS governance_count
 FROM \`${PROJECT_ID}.fraud_audit.model_governance_checks\`
 WHERE model_name = '${MODEL_NAME}'" | tail -n +2)

echo "Governance check count: ${GOVERNANCE_COUNT}"

if [[ "${GOVERNANCE_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 model governance check."
  exit 1
fi

echo
echo "6. Latest governance status validation"

LATEST_GOVERNANCE_STATUS=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT check_status
 FROM \`${PROJECT_ID}.fraud_audit.model_governance_checks\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY checked_at DESC
 LIMIT 1" | tail -n +2)

echo "Latest governance status: ${LATEST_GOVERNANCE_STATUS}"

if [[ "${LATEST_GOVERNANCE_STATUS}" != "PASSED" ]]; then
  echo "ERROR: Latest governance check did not pass."
  exit 1
fi

echo
echo "7. Latest model registry record"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   model_version_id,
   model_name,
   model_type,
   model_status,
   is_current,
   governance_status,
   registered_at
 FROM \`${PROJECT_ID}.fraud_ml.model_registry\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY registered_at DESC
 LIMIT 5"

echo
echo "8. Latest model evaluation record"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   evaluation_id,
   model_version_id,
   model_name,
   precision,
   recall,
   accuracy,
   f1_score,
   log_loss,
   roc_auc,
   evaluation_status,
   evaluated_at
 FROM \`${PROJECT_ID}.fraud_ml.model_evaluation_history\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY evaluated_at DESC
 LIMIT 5"

echo
echo "9. Latest governance check record"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   check_id,
   model_version_id,
   model_name,
   check_name,
   check_status,
   issue_summary,
   checked_at
 FROM \`${PROJECT_ID}.fraud_audit.model_governance_checks\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY checked_at DESC
 LIMIT 5"

echo
echo "========================================"
echo "Week 21 model governance validation completed successfully."
echo "========================================"