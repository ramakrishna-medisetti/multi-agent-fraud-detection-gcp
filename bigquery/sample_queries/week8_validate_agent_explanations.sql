SELECT
  COUNT(*) AS explanation_count
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_explanations`;

SELECT
  transaction_id,
  customer_id,
  merchant_category,
  amount,
  currency,
  country,
  channel,
  fraud_probability,
  recommended_action,
  agent_name,
  model_name,
  created_at
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_explanations`
ORDER BY created_at DESC
LIMIT 5;

SELECT
  transaction_id,
  SUBSTR(explanation_text, 1, 1000) AS explanation_preview
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_explanations`
ORDER BY created_at DESC
LIMIT 1;