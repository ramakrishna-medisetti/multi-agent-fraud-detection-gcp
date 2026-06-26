CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
(
  decision_id STRING,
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
  final_action STRING,
  decision_confidence STRING,
  decision_status STRING,
  risk_analysis_json STRING,
  retrieved_evidence_json STRING,
  governance_review_json STRING,
  final_decision_json STRING,
  agent_trace_json STRING,
  created_at TIMESTAMP
)
PARTITION BY DATE(created_at)
CLUSTER BY transaction_id, final_action;