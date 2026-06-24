CREATE TABLE IF NOT EXISTS `agentic-fraud-poc-1782221815.fraud_raw.transactions_raw`
(
  transaction_id STRING NOT NULL,
  customer_id STRING,
  account_id STRING,
  card_id STRING,
  merchant_id STRING,
  merchant_category STRING,
  amount NUMERIC,
  currency STRING,
  country STRING,
  device_id STRING,
  channel STRING,
  event_time TIMESTAMP,
  is_suspicious_pattern BOOL,
  risk_hint STRING,
  ingestion_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
)
PARTITION BY DATE(event_time)
CLUSTER BY customer_id, merchant_id;
