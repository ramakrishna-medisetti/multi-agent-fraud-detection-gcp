CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_transaction_risk_signals` AS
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
  high_amount_flag,
  risky_country_flag,
  risky_merchant_category_flag,
  card_not_present_flag,
  high_risk_pattern_flag,
  amount_risk_score,
  geo_risk_score,
  merchant_risk_score,
  composite_rule_risk_score,

  CASE
    WHEN composite_rule_risk_score >= 0.85 THEN 'CRITICAL'
    WHEN composite_rule_risk_score >= 0.70 THEN 'HIGH'
    WHEN composite_rule_risk_score >= 0.40 THEN 'MEDIUM'
    ELSE 'LOW'
  END AS rule_risk_band

FROM `agentic-fraud-poc-1782221815.fraud_curated.transactions_enriched`;