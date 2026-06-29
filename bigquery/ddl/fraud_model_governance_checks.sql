CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.model_governance_checks`
(
  check_id STRING NOT NULL,
  model_version_id STRING NOT NULL,
  model_name STRING NOT NULL,
  check_name STRING,
  check_status STRING,
  threshold_config JSON,
  observed_metrics JSON,
  issue_summary STRING,
  checked_at TIMESTAMP NOT NULL,
  checked_by STRING
)
PARTITION BY DATE(checked_at)
CLUSTER BY model_name, check_status, check_name;