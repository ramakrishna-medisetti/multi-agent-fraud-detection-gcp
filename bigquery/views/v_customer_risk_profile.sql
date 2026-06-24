CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_customer_risk_profile` AS
SELECT
  customer_id,
  COUNT(*) AS total_transactions,
  SUM(CASE WHEN high_amount_flag THEN 1 ELSE 0 END) AS high_amount_transactions,
  SUM(CASE WHEN risky_country_flag THEN 1 ELSE 0 END) AS risky_country_transactions,
  SUM(CASE WHEN risky_merchant_category_flag THEN 1 ELSE 0 END) AS risky_merchant_transactions,
  AVG(composite_rule_risk_score) AS avg_rule_risk_score,
  MAX(composite_rule_risk_score) AS max_rule_risk_score,
  COUNT(DISTINCT merchant_id) AS distinct_merchants,
  COUNT(DISTINCT device_id) AS distinct_devices,
  MIN(event_time) AS first_transaction_time,
  MAX(event_time) AS latest_transaction_time
FROM `agentic-fraud-poc-1782221815.fraud_curated.transactions_enriched`
GROUP BY customer_id;