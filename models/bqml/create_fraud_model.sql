CREATE OR REPLACE MODEL `agentic-fraud-poc-1782221815.fraud_ml.fraud_logistic_regression_model`
OPTIONS (
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['synthetic_fraud_label'],
  auto_class_weights = TRUE,
  data_split_method = 'AUTO_SPLIT',
  max_iterations = 20
) AS
SELECT
  CAST(synthetic_fraud_label AS STRING) AS synthetic_fraud_label,

  CAST(amount AS FLOAT64) AS amount,

  CAST(high_amount_flag AS INT64) AS high_amount_flag,
  CAST(risky_country_flag AS INT64) AS risky_country_flag,
  CAST(risky_merchant_category_flag AS INT64) AS risky_merchant_category_flag,
  CAST(card_not_present_flag AS INT64) AS card_not_present_flag,
  CAST(high_risk_pattern_flag AS INT64) AS high_risk_pattern_flag,

  amount_risk_score,
  geo_risk_score,
  merchant_risk_score,
  composite_rule_risk_score,

  customer_txn_count_1hr,
  customer_txn_count_24hr,
  customer_avg_amount_24hr,
  customer_risky_country_seen_24hr,
  customer_merchant_txn_count,
  customer_device_txn_count

FROM `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`
WHERE synthetic_fraud_label IS NOT NULL;