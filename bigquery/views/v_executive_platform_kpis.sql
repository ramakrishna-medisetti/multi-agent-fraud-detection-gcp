CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_executive_platform_kpis` AS
WITH kpis AS (
  SELECT
    CURRENT_TIMESTAMP() AS generated_at,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_raw.transactions_raw`) AS raw_transaction_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_semantic.v_fraud_predictions`) AS fraud_prediction_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`) AS agent_decision_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.fraud_cases`) AS fraud_case_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.fraud_case_reviews`) AS human_review_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.action_events`) AS action_event_count,

    (SELECT COUNT(*)
     FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
     WHERE is_current = TRUE
       AND model_status = 'ACTIVE') AS current_active_model_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`) AS model_drift_check_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`) AS retraining_readiness_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`) AS agent_evaluation_count,

    (SELECT COUNT(*) FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`) AS agent_safety_check_count,

    (SELECT COUNT(*)
     FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_safety_checks`
     WHERE severity = 'CRITICAL'
       AND check_status = 'FAILED') AS failed_critical_safety_check_count,

    (SELECT MAX(created_at)
     FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`) AS latest_decision_at,

    (SELECT MAX(checked_at)
     FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`) AS latest_drift_check_at,

    (SELECT MAX(evaluated_at)
     FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`) AS latest_agent_evaluation_at,

    (SELECT governance_status
     FROM `agentic-fraud-poc-1782221815.fraud_ml.model_registry`
     WHERE is_current = TRUE
     ORDER BY registered_at DESC
     LIMIT 1) AS current_model_governance_status,

    (SELECT check_status
     FROM `agentic-fraud-poc-1782221815.fraud_audit.model_drift_checks`
     ORDER BY checked_at DESC
     LIMIT 1) AS latest_drift_check_status,

    (SELECT readiness_status
     FROM `agentic-fraud-poc-1782221815.fraud_ml.retraining_readiness`
     ORDER BY checked_at DESC
     LIMIT 1) AS latest_retraining_readiness_status,

    (SELECT evaluation_status
     FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_evaluation_results`
     ORDER BY evaluated_at DESC
     LIMIT 1) AS latest_agent_evaluation_status
)
SELECT
  *,
  CASE
    WHEN current_active_model_count = 1
     AND current_model_governance_status = 'PASSED'
     AND latest_drift_check_status = 'PASSED'
     AND latest_agent_evaluation_status = 'PASSED'
     AND failed_critical_safety_check_count = 0
    THEN 'GREEN'
    ELSE 'AMBER'
  END AS executive_readiness_status
FROM kpis;