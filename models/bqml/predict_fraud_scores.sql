CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_ml.fraud_predictions`
AS
WITH prediction_input AS (
  SELECT
    transaction_id,
    customer_id,
    account_id,
    card_id,
    merchant_id,
    merchant_category,
    CAST(amount AS FLOAT64) AS amount,
    currency,
    country,
    device_id,
    channel,
    event_time,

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
    customer_device_txn_count,

    synthetic_fraud_label

  FROM `agentic-fraud-poc-1782221815.fraud_ml.transaction_features`
),

predictions AS (
  SELECT
    *
  FROM
    ML.PREDICT(
      MODEL `agentic-fraud-poc-1782221815.fraud_ml.fraud_logistic_regression_model`,
      (
        SELECT
          *
        FROM prediction_input
      )
    )
)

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

  synthetic_fraud_label,
  predicted_synthetic_fraud_label AS predicted_fraud_label,

  (
    SELECT prob
    FROM UNNEST(predicted_synthetic_fraud_label_probs)
    WHERE label = '1'
  ) AS fraud_probability,

  CASE
    WHEN (
      SELECT prob
      FROM UNNEST(predicted_synthetic_fraud_label_probs)
      WHERE label = '1'
    ) >= 0.85 THEN 'BLOCK'
    WHEN (
      SELECT prob
      FROM UNNEST(predicted_synthetic_fraud_label_probs)
      WHERE label = '1'
    ) >= 0.60 THEN 'VERIFY'
    WHEN (
      SELECT prob
      FROM UNNEST(predicted_synthetic_fraud_label_probs)
      WHERE label = '1'
    ) >= 0.40 THEN 'HUMAN_REVIEW'
    ELSE 'ALLOW'
  END AS recommended_action,

  CURRENT_TIMESTAMP() AS prediction_created_time

FROM predictions;