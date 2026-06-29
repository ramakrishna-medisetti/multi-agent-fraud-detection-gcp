CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
(
  evaluation_id STRING NOT NULL,
  decision_id STRING NOT NULL,
  transaction_id STRING,
  final_action STRING,
  evaluation_name STRING,
  evaluation_status STRING,
  evaluation_score FLOAT64,
  evaluation_summary STRING,
  evaluated_dimensions JSON,
  evaluated_at TIMESTAMP NOT NULL,
  evaluated_by STRING
)
PARTITION BY DATE(evaluated_at)
CLUSTER BY evaluation_name, evaluation_status, final_action;