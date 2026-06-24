CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`
PARTITION BY DATE(event_time)
CLUSTER BY customer_id, merchant_id
AS
SELECT
  transaction_id,
  customer_id,
  account_id,
  card_id,
  merchant_id,
  merchant_category,
  amount,
  currency,
  country,
  device_id,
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

  COUNT(*) OVER (
    PARTITION BY customer_id
    ORDER BY UNIX_SECONDS(event_time)
    RANGE BETWEEN 3600 PRECEDING AND CURRENT ROW
  ) AS customer_txn_count_1hr,

  COUNT(*) OVER (
    PARTITION BY customer_id
    ORDER BY UNIX_SECONDS(event_time)
    RANGE BETWEEN 86400 PRECEDING AND CURRENT ROW
  ) AS customer_txn_count_24hr,

  AVG(CAST(amount AS FLOAT64)) OVER (
    PARTITION BY customer_id
    ORDER BY UNIX_SECONDS(event_time)
    RANGE BETWEEN 86400 PRECEDING AND CURRENT ROW
  ) AS customer_avg_amount_24hr,

  MAX(CASE WHEN risky_country_flag THEN 1 ELSE 0 END) OVER (
    PARTITION BY customer_id
    ORDER BY UNIX_SECONDS(event_time)
    RANGE BETWEEN 86400 PRECEDING AND CURRENT ROW
  ) AS customer_risky_country_seen_24hr,

  COUNT(*) OVER (
    PARTITION BY customer_id, merchant_id
  ) AS customer_merchant_txn_count,

  COUNT(*) OVER (
    PARTITION BY customer_id, device_id
  ) AS customer_device_txn_count,

  CASE
    WHEN composite_rule_risk_score >= 0.75 THEN 1
    ELSE 0
  END AS synthetic_fraud_label,

  CURRENT_TIMESTAMP() AS feature_created_time

FROM `agentic-fraud-poc-1782221815.fraud_curated.transactions_enriched`;