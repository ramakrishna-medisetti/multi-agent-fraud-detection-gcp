CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_curated.transactions_enriched`
PARTITION BY DATE(event_time)
CLUSTER BY customer_id, merchant_id
AS
WITH deduped AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY transaction_id
      ORDER BY ingestion_time DESC
    ) AS rn
  FROM `agentic-fraud-poc-1782221815.fraud_raw.transactions_raw`
),

base AS (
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
    is_suspicious_pattern,
    risk_hint,
    ingestion_time,

    CASE WHEN amount >= 50000 THEN TRUE ELSE FALSE END AS high_amount_flag,

    CASE
      WHEN country IN ('RU', 'IR', 'NG', 'KP') THEN TRUE
      ELSE FALSE
    END AS risky_country_flag,

    CASE
      WHEN merchant_category IN ('CRYPTO', 'GAMBLING', 'HIGH_VALUE_ELECTRONICS') THEN TRUE
      ELSE FALSE
    END AS risky_merchant_category_flag,

    CASE
      WHEN channel IN ('ECOM', 'MOBILE') THEN TRUE
      ELSE FALSE
    END AS card_not_present_flag,

    CASE
      WHEN is_suspicious_pattern = TRUE OR risk_hint = 'HIGH_RISK_PATTERN' THEN TRUE
      ELSE FALSE
    END AS high_risk_pattern_flag
  FROM deduped
  WHERE rn = 1
),

scored AS (
  SELECT
    *,

    CASE
      WHEN amount >= 150000 THEN 1.00
      WHEN amount >= 100000 THEN 0.90
      WHEN amount >= 50000 THEN 0.75
      WHEN amount >= 10000 THEN 0.40
      ELSE 0.10
    END AS amount_risk_score,

    CASE
      WHEN country IN ('KP', 'IR') THEN 1.00
      WHEN country IN ('RU', 'NG') THEN 0.80
      WHEN country IN ('AE', 'SG') THEN 0.30
      ELSE 0.10
    END AS geo_risk_score,

    CASE
      WHEN merchant_category = 'CRYPTO' THEN 1.00
      WHEN merchant_category = 'GAMBLING' THEN 0.90
      WHEN merchant_category = 'HIGH_VALUE_ELECTRONICS' THEN 0.75
      WHEN merchant_category = 'TRAVEL' THEN 0.40
      ELSE 0.10
    END AS merchant_risk_score
  FROM base
)

SELECT
  *,
  LEAST(
    1.00,
    amount_risk_score * 0.35
    + geo_risk_score * 0.30
    + merchant_risk_score * 0.25
    + CASE WHEN card_not_present_flag THEN 0.10 ELSE 0.00 END
  ) AS composite_rule_risk_score,
  CURRENT_TIMESTAMP() AS curated_created_time
FROM scored;