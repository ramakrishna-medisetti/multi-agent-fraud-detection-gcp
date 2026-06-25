SELECT
  COUNT(*) AS feature_count
FROM `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`;

SELECT
  COUNT(*) AS prediction_count
FROM `agentic-fraud-poc-1782221815.fraud_ml.fraud_predictions`;

SELECT
  predicted_risk_band,
  recommended_action,
  COUNT(*) AS transaction_count
FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_fraud_predictions`
GROUP BY predicted_risk_band, recommended_action
ORDER BY transaction_count DESC;

SELECT
  transaction_id,
  customer_id,
  merchant_category,
  amount,
  country,
  channel,
  fraud_probability,
  recommended_action
FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_fraud_predictions`
ORDER BY fraud_probability DESC
LIMIT 10;

SELECT
  recommended_action,
  COUNT(*) AS action_count
FROM `agentic-fraud-poc-1782221815.fraud_ml.fraud_predictions`
GROUP BY recommended_action
ORDER BY action_count DESC;