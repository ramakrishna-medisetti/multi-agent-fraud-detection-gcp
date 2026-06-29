CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.fraud_case_status_history`
(
  history_id STRING NOT NULL,
  case_id STRING NOT NULL,
  decision_id STRING,
  old_status STRING,
  new_status STRING,
  status_reason STRING,
  changed_by STRING,
  changed_at TIMESTAMP NOT NULL
)
PARTITION BY DATE(changed_at)
CLUSTER BY case_id, new_status;