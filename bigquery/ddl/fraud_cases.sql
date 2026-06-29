CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.fraud_cases`
(
  case_id STRING NOT NULL,
  decision_id STRING,
  transaction_id STRING,
  final_action STRING,
  case_status STRING,
  priority STRING,
  assigned_queue STRING,
  case_summary STRING,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP,
  created_by STRING
)
PARTITION BY DATE(created_at)
CLUSTER BY case_status, priority, assigned_queue;