CREATE OR REPLACE TABLE `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`
(
  document_id STRING,
  document_type STRING,
  title STRING,
  domain STRING,
  risk_category STRING,
  gcs_uri STRING,
  version STRING,
  effective_date DATE,
  owner STRING,
  tags ARRAY<STRING>,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);