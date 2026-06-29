CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
(
  readiness_id STRING NOT NULL,
  model_version_id STRING NOT NULL,
  model_name STRING NOT NULL,
  readiness_status STRING,
  retraining_recommended BOOL,
  reason_summary STRING,
  feature_row_count INT64,
  high_risk_rate FLOAT64,
  critical_risk_rate FLOAT64,
  average_fraud_probability FLOAT64,
  checked_at TIMESTAMP NOT NULL,
  checked_by STRING
)
PARTITION BY DATE(checked_at)
CLUSTER BY model_name, readiness_status;