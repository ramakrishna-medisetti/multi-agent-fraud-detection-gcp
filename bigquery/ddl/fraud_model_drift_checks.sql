CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
(
  drift_check_id STRING NOT NULL,
  model_version_id STRING NOT NULL,
  model_name STRING NOT NULL,
  check_name STRING,
  check_status STRING,
  baseline_window STRING,
  current_window STRING,
  baseline_metrics JSON,
  current_metrics JSON,
  drift_summary STRING,
  retraining_recommended BOOL,
  checked_at TIMESTAMP NOT NULL,
  checked_by STRING
)
PARTITION BY DATE(checked_at)
CLUSTER BY model_name, check_status, check_name;