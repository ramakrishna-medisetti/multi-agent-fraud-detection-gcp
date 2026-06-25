SELECT
  COUNT(*) AS total_knowledge_documents
FROM `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`;

SELECT
  document_type,
  COUNT(*) AS document_count
FROM `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`
GROUP BY document_type
ORDER BY document_type;

SELECT
  document_id,
  title,
  risk_category,
  gcs_uri
FROM `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`
ORDER BY document_type, document_id;

SELECT
  document_id,
  title,
  risk_category,
  tags
FROM `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`
WHERE 'crypto' IN UNNEST(tags)
ORDER BY document_id;

SELECT
  document_id,
  title,
  risk_category,
  tags
FROM `agentic-fraud-poc-1782221815.fraud_semantic.knowledge_document_metadata`
WHERE 'velocity' IN UNNEST(tags)
ORDER BY document_id;