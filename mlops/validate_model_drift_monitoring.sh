#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
MODEL_NAME="fraud_logistic_regression_model"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_ml" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

echo "========================================"
echo "Week 22 Model Drift Monitoring Validation"
echo "========================================"

echo
echo "1. Drift table validation"

bq show "${PROJECT_ID}:fraud_audit.model_drift_checks" >/dev/null
echo "model_drift_checks table found."

bq show "${PROJECT_ID}:fraud_ml.retraining_readiness" >/dev/null
echo "retraining_readiness table found."

echo
echo "2. Current model validation"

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
  echo "ERROR: Expected exactly 1 current active model."
  exit 1
fi

echo
echo "3. Drift check count validation"

DRIFT_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS drift_count
 FROM \`${PROJECT_ID}.fraud_audit.model_drift_checks\`
 WHERE model_name = '${MODEL_NAME}'" | tail -n +2)

echo "Drift check count: ${DRIFT_COUNT}"

if [[ "${DRIFT_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 drift check record."
  exit 1
fi

echo
echo "4. Retraining readiness count validation"

READINESS_COUNT=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT COUNT(*) AS readiness_count
 FROM \`${PROJECT_ID}.fraud_ml.retraining_readiness\`
 WHERE model_name = '${MODEL_NAME}'" | tail -n +2)

echo "Retraining readiness count: ${READINESS_COUNT}"

if [[ "${READINESS_COUNT}" -lt 1 ]]; then
  echo "ERROR: Expected at least 1 retraining readiness record."
  exit 1
fi

echo
echo "5. Latest drift check validation"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   drift_check_id,
   model_version_id,
   model_name,
   check_name,
   check_status,
   drift_summary,
   retraining_recommended,
   checked_at
 FROM \`${PROJECT_ID}.fraud_audit.model_drift_checks\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY checked_at DESC
 LIMIT 1"

echo
echo "6. Latest retraining readiness validation"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false \
"SELECT
   readiness_id,
   model_version_id,
   model_name,
   readiness_status,
   retraining_recommended,
   feature_row_count,
   high_risk_rate,
   critical_risk_rate,
   average_fraud_probability,
   checked_at
 FROM \`${PROJECT_ID}.fraud_ml.retraining_readiness\`
 WHERE model_name = '${MODEL_NAME}'
 ORDER BY checked_at DESC
 LIMIT 1"

echo
echo "========================================"
echo "Week 22 model drift monitoring validation completed successfully."
echo "========================================"