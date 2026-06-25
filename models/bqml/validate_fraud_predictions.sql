SELECT
  transaction_id,
  customer_id,
  merchant_category,
  amount,
  currency,
  country,
  channel,
  synthetic_fraud_label,
  predicted_fraud_label,
  fraud_probability,
  recommended_action,
  event_time
FROM `agentic-fraud-poc-1782221815.fraud_ml.fraud_predictions`
ORDER BY fraud_probability DESC
LIMIT 20;