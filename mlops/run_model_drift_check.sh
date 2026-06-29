#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
MODEL_NAME="fraud_logistic_regression_model"
CHECKED_BY="week22-model-drift-retraining-readiness"

BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:fraud_ml" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

DRIFT_CHECK_ID="DRIFT-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
READINESS_ID="READY-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"

echo "========================================"
echo "Week 22 Model Drift and Retraining Readiness"
echo "========================================"

echo
echo "1. Resolving current model version"

CURRENT_MODEL_VERSION=$(bq query \
  --quiet \
  --location="${BQ_LOCATION}" \
  --use_legacy_sql=false \
  --format=csv \
"SELECT model_version_id
 FROM \`${PROJECT_ID}.fraud_ml.model_registry\`
 WHERE model_name = '${MODEL_NAME}'
   AND is_current = TRUE
   AND model_status = 'ACTIVE'
 ORDER BY registered_at DESC
 LIMIT 1" | tail -n +2)

if [[ -z "${CURRENT_MODEL_VERSION}" ]]; then
  echo "ERROR: No current active model found."
  exit 1
fi

echo "Current model version: ${CURRENT_MODEL_VERSION}"
echo "Drift check ID: ${DRIFT_CHECK_ID}"
echo "Readiness ID: ${READINESS_ID}"

echo
echo "2. Running model prediction distribution and drift checks"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false <<SQL
DECLARE feature_row_count INT64;
DECLARE high_risk_rate FLOAT64;
DECLARE critical_risk_rate FLOAT64;
DECLARE average_fraud_probability FLOAT64;
DECLARE max_fraud_probability FLOAT64;
DECLARE avg_amount FLOAT64;
DECLARE high_amount_rate FLOAT64;
DECLARE drift_status STRING;
DECLARE retraining_recommended BOOL;
DECLARE drift_summary STRING;
DECLARE readiness_status STRING;

CREATE TEMP TABLE current_predictions AS
SELECT
  transaction_id,
  amount,
  fraud_probability,
  predicted_risk_band,
  recommended_action
FROM \`${PROJECT_ID}.fraud_semantic.v_fraud_predictions\`;

SET feature_row_count = (
  SELECT COUNT(*)
  FROM current_predictions
);

SET high_risk_rate = (
  SELECT SAFE_DIVIDE(COUNTIF(predicted_risk_band IN ('HIGH', 'CRITICAL')), COUNT(*))
  FROM current_predictions
);

SET critical_risk_rate = (
  SELECT SAFE_DIVIDE(COUNTIF(predicted_risk_band = 'CRITICAL'), COUNT(*))
  FROM current_predictions
);

SET average_fraud_probability = (
  SELECT AVG(fraud_probability)
  FROM current_predictions
);

SET max_fraud_probability = (
  SELECT MAX(fraud_probability)
  FROM current_predictions
);

SET avg_amount = (
  SELECT AVG(amount)
  FROM current_predictions
);

SET high_amount_rate = (
  SELECT SAFE_DIVIDE(COUNTIF(amount >= 10000), COUNT(*))
  FROM current_predictions
);

SET drift_status = (
  SELECT
    CASE
      WHEN feature_row_count < 50 THEN 'WARN'
      WHEN high_risk_rate > 0.60 THEN 'WARN'
      WHEN average_fraud_probability > 0.50 THEN 'WARN'
      ELSE 'PASSED'
    END
);

SET retraining_recommended = (
  SELECT
    CASE
      WHEN drift_status = 'WARN' THEN TRUE
      ELSE FALSE
    END
);

SET readiness_status = (
  SELECT
    CASE
      WHEN retraining_recommended THEN 'REVIEW_REQUIRED'
      ELSE 'NOT_REQUIRED'
    END
);

SET drift_summary = (
  SELECT
    CASE
      WHEN feature_row_count < 50 THEN 'Limited feature sample size. Monitor before retraining.'
      WHEN high_risk_rate > 0.60 THEN 'High-risk prediction rate exceeded baseline threshold.'
      WHEN average_fraud_probability > 0.50 THEN 'Average fraud probability exceeded baseline threshold.'
      ELSE 'No material prediction distribution drift detected against baseline thresholds.'
    END
);

INSERT INTO \`${PROJECT_ID}.fraud_audit.model_drift_checks\`
(
  drift_check_id,
  model_version_id,
  model_name,
  check_name,
  check_status,
  baseline_window,
  current_window,
  baseline_metrics,
  current_metrics,
  drift_summary,
  retraining_recommended,
  checked_at,
  checked_by
)
VALUES
(
  '${DRIFT_CHECK_ID}',
  '${CURRENT_MODEL_VERSION}',
  '${MODEL_NAME}',
  'PREDICTION_DISTRIBUTION_DRIFT_CHECK',
  drift_status,
  'Week 21 registered model baseline',
  'Current fraud_ml.transaction_features snapshot',
  TO_JSON(STRUCT(
    0.60 AS max_high_risk_rate,
    0.50 AS max_average_fraud_probability,
    50 AS min_feature_row_count
  )),
  TO_JSON(STRUCT(
    feature_row_count,
    high_risk_rate,
    critical_risk_rate,
    average_fraud_probability,
    max_fraud_probability,
    avg_amount,
    high_amount_rate
  )),
  drift_summary,
  retraining_recommended,
  CURRENT_TIMESTAMP(),
  '${CHECKED_BY}'
);

INSERT INTO \`${PROJECT_ID}.fraud_ml.retraining_readiness\`
(
  readiness_id,
  model_version_id,
  model_name,
  readiness_status,
  retraining_recommended,
  reason_summary,
  feature_row_count,
  high_risk_rate,
  critical_risk_rate,
  average_fraud_probability,
  checked_at,
  checked_by
)
VALUES
(
  '${READINESS_ID}',
  '${CURRENT_MODEL_VERSION}',
  '${MODEL_NAME}',
  readiness_status,
  retraining_recommended,
  drift_summary,
  feature_row_count,
  high_risk_rate,
  critical_risk_rate,
  average_fraud_probability,
  CURRENT_TIMESTAMP(),
  '${CHECKED_BY}'
);
SQL

echo
echo "3. Latest drift check"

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
 ORDER BY checked_at DESC
 LIMIT 5"

echo
echo "4. Latest retraining readiness record"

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
 ORDER BY checked_at DESC
 LIMIT 5"

echo
echo "========================================"
echo "Week 22 model drift and retraining readiness completed successfully."
echo "========================================"