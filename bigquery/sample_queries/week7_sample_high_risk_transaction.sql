SELECT
  transaction_id,
  customer_id,
  merchant_id,
  merchant_category,
  amount,
  currency,
  country,
  channel,
  event_time,
  synthetic_fraud_label,
  predicted_fraud_label,
  fraud_probability,
  predicted_risk_band,
  recommended_action
FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_fraud_predictions`
WHERE recommended_action IN ('BLOCK', 'VERIFY')
ORDER BY fraud_probability DESC
LIMIT 1;