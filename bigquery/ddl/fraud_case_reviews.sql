CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_audit.fraud_case_reviews`
(
  review_id STRING NOT NULL,
  case_id STRING NOT NULL,
  decision_id STRING,
  transaction_id STRING,
  reviewer_id STRING,
  review_outcome STRING,
  reviewer_notes STRING,
  recommended_next_action STRING,
  previous_case_status STRING,
  new_case_status STRING,
  reviewed_at TIMESTAMP NOT NULL,
  created_by STRING
)
PARTITION BY DATE(reviewed_at)
CLUSTER BY review_outcome, reviewer_id, recommended_next_action;