CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
(
  model_version_id STRING NOT NULL,
  model_name STRING NOT NULL,
  model_full_name STRING NOT NULL,
  model_type STRING,
  training_source_table STRING,
  feature_table STRING,
  label_column STRING,
  model_status STRING,
  is_current BOOL,
  governance_status STRING,
  performance_summary JSON,
  registered_at TIMESTAMP NOT NULL,
  registered_by STRING
)
PARTITION BY DATE(registered_at)
CLUSTER BY model_name, model_status, governance_status;