CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_fraud_predictions` AS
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
  recommended_action,

  CASE
    WHEN fraud_probability >= 0.85 THEN 'CRITICAL'
    WHEN fraud_probability >= 0.60 THEN 'HIGH'
    WHEN fraud_probability >= 0.40 THEN 'MEDIUM'
    ELSE 'LOW'
  END AS predicted_risk_band,

  prediction_created_time

FROM `agentic-fraud-poc-1782221815.fraud_ml.fraud_predictions`;