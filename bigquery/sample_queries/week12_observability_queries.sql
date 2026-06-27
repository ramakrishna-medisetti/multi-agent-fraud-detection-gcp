-- Week 12 Observability Validation Queries

-- 1. Latest agent decisions
SELECT
  decision_id,
  transaction_id,
  final_action,
  decision_confidence,
  decision_status,
  created_at
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
ORDER BY created_at DESC
LIMIT 10;

-- 2. Decision count by action
SELECT
  final_action,
  COUNT(*) AS decision_count
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
GROUP BY final_action
ORDER BY decision_count DESC;

-- 3. Decision count by status
SELECT
  decision_status,
  COUNT(*) AS decision_count
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
GROUP BY decision_status
ORDER BY decision_count DESC;

-- 4. Latest Cloud Run API validation decision
SELECT
  decision_id,
  transaction_id,
  final_action,
  decision_confidence,
  decision_status,
  created_at
FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
WHERE transaction_id = 'TXN-b3d90e25-bd99-42ae-8130-a4a7c7ef2db2'
ORDER BY created_at DESC
LIMIT 5;