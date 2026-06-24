SELECT
  COUNT(*) AS raw_count
FROM `agentic-fraud-poc-1782221815.fraud_raw.transactions_raw`;

SELECT
  COUNT(*) AS enriched_count
FROM `agentic-fraud-poc-1782221815.fraud_curated.transactions_enriched`;

SELECT
  COUNT(*) AS feature_count
FROM `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`;

SELECT
  rule_risk_band,
  COUNT(*) AS transaction_count
FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_transaction_risk_signals`
GROUP BY rule_risk_band
ORDER BY transaction_count DESC;

SELECT
  transaction_id,
  customer_id,
  merchant_category,
  amount,
  country,
  channel,
  composite_rule_risk_score,
  synthetic_fraud_label
FROM `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`
ORDER BY composite_rule_risk_score DESC
LIMIT 10;

SELECT
  customer_id,
  total_transactions,
  high_amount_transactions,
  risky_country_transactions,
  risky_merchant_transactions,
  avg_rule_risk_score,
  max_rule_risk_score
FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_customer_risk_profile`
ORDER BY max_rule_risk_score DESC
LIMIT 10;