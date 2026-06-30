CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_executive_ai_governance_summary` AS
SELECT
  'MODEL_GOVERNANCE' AS governance_area,
  COALESCE((
    SELECT governance_status
    FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
    WHERE is_current = TRUE
    ORDER BY registered_at DESC
    LIMIT 1
  ), 'UNKNOWN') AS latest_status,
  CASE
    WHEN (
      SELECT governance_status
      FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
      WHERE is_current = TRUE
      ORDER BY registered_at DESC
      LIMIT 1
    ) = 'PASSED'
    THEN 1.0 ELSE 0.0
  END AS health_score,
  CONCAT(
    'Current active model count: ',
    CAST((
      SELECT COUNT(*)
      FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
      WHERE is_current = TRUE
        AND model_status = 'ACTIVE'
    ) AS STRING)
  ) AS evidence_summary,
  (
    SELECT MAX(registered_at)
    FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
    WHERE is_current = TRUE
  ) AS last_checked_at

UNION ALL

SELECT
  'MODEL_DRIFT_MONITORING' AS governance_area,
  COALESCE((
    SELECT check_status
    FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
    ORDER BY checked_at DESC
    LIMIT 1
  ), 'UNKNOWN') AS latest_status,
  CASE
    WHEN (
      SELECT check_status
      FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
      ORDER BY checked_at DESC
      LIMIT 1
    ) = 'PASSED'
    THEN 1.0 ELSE 0.5
  END AS health_score,
  COALESCE((
    SELECT drift_summary
    FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
    ORDER BY checked_at DESC
    LIMIT 1
  ), 'No drift check available.') AS evidence_summary,
  (
    SELECT MAX(checked_at)
    FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
  ) AS last_checked_at

UNION ALL

SELECT
  'RETRAINING_READINESS' AS governance_area,
  COALESCE((
    SELECT readiness_status
    FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
    ORDER BY checked_at DESC
    LIMIT 1
  ), 'UNKNOWN') AS latest_status,
  CASE
    WHEN (
      SELECT retraining_recommended
      FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
      ORDER BY checked_at DESC
      LIMIT 1
    ) = FALSE
    THEN 1.0 ELSE 0.5
  END AS health_score,
  COALESCE((
    SELECT reason_summary
    FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
    ORDER BY checked_at DESC
    LIMIT 1
  ), 'No retraining readiness check available.') AS evidence_summary,
  (
    SELECT MAX(checked_at)
    FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
  ) AS last_checked_at

UNION ALL

SELECT
  'AGENT_SAFETY_EVALUATION' AS governance_area,
  COALESCE((
    SELECT evaluation_status
    FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
    ORDER BY evaluated_at DESC
    LIMIT 1
  ), 'UNKNOWN') AS latest_status,
  COALESCE((
    SELECT evaluation_score
    FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
    ORDER BY evaluated_at DESC
    LIMIT 1
  ), 0.0) AS health_score,
  COALESCE((
    SELECT evaluation_summary
    FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
    ORDER BY evaluated_at DESC
    LIMIT 1
  ), 'No agent evaluation available.') AS evidence_summary,
  (
    SELECT MAX(evaluated_at)
    FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
  ) AS last_checked_at

UNION ALL

SELECT
  'CRITICAL_SAFETY_CONTROLS' AS governance_area,
  CASE
    WHEN (
      SELECT COUNT(*)
      FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
      WHERE severity = 'CRITICAL'
        AND check_status = 'FAILED'
    ) = 0
    THEN 'PASSED'
    ELSE 'FAILED'
  END AS latest_status,
  CASE
    WHEN (
      SELECT COUNT(*)
      FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
      WHERE severity = 'CRITICAL'
        AND check_status = 'FAILED'
    ) = 0
    THEN 1.0
    ELSE 0.0
  END AS health_score,
  CONCAT(
    'Failed critical safety checks: ',
    CAST((
      SELECT COUNT(*)
      FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
      WHERE severity = 'CRITICAL'
        AND check_status = 'FAILED'
    ) AS STRING)
  ) AS evidence_summary,
  (
    SELECT MAX(checked_at)
    FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
  ) AS last_checked_at;