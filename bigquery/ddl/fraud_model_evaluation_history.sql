CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_ml.model_evaluation_history`
(
  evaluation_id STRING NOT NULL,
  model_version_id STRING NOT NULL,
  model_name STRING NOT NULL,
  precision FLOAT64,
  recall FLOAT64,
  accuracy FLOAT64,
  f1_score FLOAT64,
  log_loss FLOAT64,
  roc_auc FLOAT64,
  evaluation_status STRING,
  evaluation_notes STRING,
  evaluated_at TIMESTAMP NOT NULL,
  evaluated_by STRING
)
PARTITION BY DATE(evaluated_at)
CLUSTER BY model_name, evaluation_status;