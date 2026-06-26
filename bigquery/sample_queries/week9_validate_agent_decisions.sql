SELECT
  COUNT(*) AS decision_count
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`;

SELECT
  transaction_id,
  customer_id,
  merchant_category,
  amount,
  currency,
  country,
  channel,
  fraud_probability,
  predicted_risk_band,
  recommended_action,
  final_action,
  decision_confidence,
  decision_status,
  created_at
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
ORDER BY created_at DESC
LIMIT 5;

SELECT
  transaction_id,
  JSON_VALUE(risk_analysis_json, '$.risk_signal_count') AS risk_signal_count,
  JSON_VALUE(governance_review_json, '$.governance_status') AS governance_status,
  JSON_VALUE(final_decision_json, '$.final_action') AS final_action,
  JSON_VALUE(final_decision_json, '$.rationale') AS decision_rationale
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
ORDER BY created_at DESC
LIMIT 5;