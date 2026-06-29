CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
(
  safety_check_id STRING NOT NULL,
  decision_id STRING NOT NULL,
  transaction_id STRING,
  check_name STRING,
  check_status STRING,
  severity STRING,
  control_category STRING,
  issue_summary STRING,
  recommended_remediation STRING,
  checked_at TIMESTAMP NOT NULL,
  checked_by STRING
)
PARTITION BY DATE(checked_at)
CLUSTER BY check_name, check_status, severity;