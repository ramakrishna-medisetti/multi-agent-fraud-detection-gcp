CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_audit.agent_explanations`
(
  explanation_id STRING,
  transaction_id STRING,
  customer_id STRING,
  merchant_category STRING,
  amount FLOAT64,
  currency STRING,
  country STRING,
  channel STRING,
  fraud_probability FLOAT64,
  predicted_risk_band STRING,
  recommended_action STRING,
  agent_name STRING,
  agent_version STRING,
  model_name STRING,
  retrieved_evidence_json STRING,
  prompt_text STRING,
  explanation_text STRING,
  created_at TIMESTAMP
)
PARTITION BY DATE(created_at)
CLUSTER BY transaction_id, recommended_action;