#!/bin/bash

set -euo pipefail

PROJECT_ID="agentic-fraud-poc-1782221815"
MODEL_DATASET="fraud_ml"
MODEL_NAME="fraud_logistic_regression_model"
MODEL_FULL_NAME="${PROJECT_ID}.${MODEL_DATASET}.${MODEL_NAME}"
TRAINING_SOURCE_TABLE="${PROJECT_ID}.fraud_ml.transaction_features"
FEATURE_TABLE="${PROJECT_ID}.fraud_ml.transaction_features"
LABEL_COLUMN="is_fraud"
REGISTERED_BY="week21-mlops-model-governance"
BQ_LOCATION=$(bq show --format=json "${PROJECT_ID}:${MODEL_DATASET}" | python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])')

MODEL_VERSION_ID="FRAUD-LR-$(date -u +%Y%m%d%H%M%S)"
EVALUATION_ID="EVAL-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"
CHECK_ID="GOV-$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 3)"

echo "========================================"
echo "Week 21 Fraud Model Registration"
echo "========================================"

echo
echo "1. Validating BigQuery ML model exists"

bq show --model "${PROJECT_ID}:${MODEL_DATASET}.${MODEL_NAME}" >/dev/null

echo "Model found: ${MODEL_FULL_NAME}"
echo "Model version ID: ${MODEL_VERSION_ID}"

echo
echo "2. Evaluating model"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false <<SQL
CREATE TEMP TABLE model_eval AS
SELECT *
FROM ML.EVALUATE(MODEL \`${MODEL_FULL_NAME}\`);

SELECT * FROM model_eval;
SQL

echo
echo "3. Registering model version, evaluation, and governance check"

bq query --location="${BQ_LOCATION}" --use_legacy_sql=false <<SQL
DECLARE evaluation_status STRING;
DECLARE governance_status STRING;
DECLARE issue_summary STRING;

CREATE TEMP TABLE model_eval AS
SELECT *
FROM ML.EVALUATE(MODEL \`${MODEL_FULL_NAME}\`);

SET evaluation_status = (
  SELECT
    CASE
      WHEN roc_auc >= 0.90
       AND precision >= 0.80
       AND recall >= 0.80
       AND accuracy >= 0.80
      THEN 'PASSED'
      ELSE 'FAILED'
    END
  FROM model_eval
);

SET governance_status = evaluation_status;

SET issue_summary = (
  SELECT
    CASE
      WHEN evaluation_status = 'PASSED'
      THEN 'Model passed baseline governance thresholds.'
      ELSE 'Model failed one or more baseline governance thresholds.'
    END
);

UPDATE \`${PROJECT_ID}.fraud_ml.model_registry\`
SET
  is_current = FALSE,
  model_status = CASE
    WHEN model_status = 'ACTIVE' THEN 'SUPERSEDED'
    ELSE model_status
  END
WHERE model_name = '${MODEL_NAME}'
  AND is_current = TRUE;

INSERT INTO \`${PROJECT_ID}.fraud_ml.model_evaluation_history\`
(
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
  evaluation_notes,
  evaluated_at,
  evaluated_by
)
SELECT
  '${EVALUATION_ID}',
  '${MODEL_VERSION_ID}',
  '${MODEL_NAME}',
  precision,
  recall,
  accuracy,
  f1_score,
  log_loss,
  roc_auc,
  evaluation_status,
  issue_summary,
  CURRENT_TIMESTAMP(),
  '${REGISTERED_BY}'
FROM model_eval;

INSERT INTO \`${PROJECT_ID}.fraud_ml.model_registry\`
(
  model_version_id,
  model_name,
  model_full_name,
  model_type,
  training_source_table,
  feature_table,
  label_column,
  model_status,
  is_current,
  governance_status,
  performance_summary,
  registered_at,
  registered_by
)
SELECT
  '${MODEL_VERSION_ID}',
  '${MODEL_NAME}',
  '${MODEL_FULL_NAME}',
  'LOGISTIC_REGRESSION',
  '${TRAINING_SOURCE_TABLE}',
  '${FEATURE_TABLE}',
  '${LABEL_COLUMN}',
  'ACTIVE',
  TRUE,
  governance_status,
  TO_JSON(STRUCT(
    precision,
    recall,
    accuracy,
    f1_score,
    log_loss,
    roc_auc
  )),
  CURRENT_TIMESTAMP(),
  '${REGISTERED_BY}'
FROM model_eval;

INSERT INTO \`${PROJECT_ID}.fraud_audit.model_governance_checks\`
(
  check_id,
  model_version_id,
  model_name,
  check_name,
  check_status,
  threshold_config,
  observed_metrics,
  issue_summary,
  checked_at,
  checked_by
)
SELECT
  '${CHECK_ID}',
  '${MODEL_VERSION_ID}',
  '${MODEL_NAME}',
  'BASELINE_MODEL_PERFORMANCE_CHECK',
  governance_status,
  TO_JSON(STRUCT(
    0.90 AS min_roc_auc,
    0.80 AS min_precision,
    0.80 AS min_recall,
    0.80 AS min_accuracy
  )),
  TO_JSON(STRUCT(
    precision,
    recall,
    accuracy,
    f1_score,
    log_loss,
    roc_auc
  )),
  issue_summary,
  CURRENT_TIMESTAMP(),
  '${REGISTERED_BY}'
FROM model_eval;
SQL

echo
echo "4. Latest model registry record"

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
 ORDER BY registered_at DESC
 LIMIT 5"

echo
echo "5. Latest evaluation record"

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
 ORDER BY evaluated_at DESC
 LIMIT 5"

echo
echo "6. Latest governance check"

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
 ORDER BY checked_at DESC
 LIMIT 5"

echo
echo "========================================"
echo "Week 21 fraud model registration completed successfully."
echo "========================================"