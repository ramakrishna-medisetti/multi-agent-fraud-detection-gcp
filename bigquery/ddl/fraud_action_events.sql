CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.action_events`
(
  action_event_id STRING NOT NULL,
  case_id STRING,
  decision_id STRING,
  transaction_id STRING,
  event_type STRING,
  final_action STRING,
  action_type STRING,
  action_status STRING,
  target_system STRING,
  action_payload JSON,
  published_to_pubsub BOOL,
  pubsub_topic STRING,
  governance_status STRING,
  created_at TIMESTAMP NOT NULL,
  created_by STRING
)
PARTITION BY DATE(created_at)
CLUSTER BY event_type, action_status, target_system;