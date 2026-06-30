CREATE OR REPLACE VIEW `agentic-fraud-poc-1782221815.fraud_semantic.v_executive_fraud_operations_summary` AS
WITH decisions AS (
  SELECT
    final_action,
    COUNT(*) AS decision_count,
    MAX(created_at) AS latest_decision_at
  FROM `agentic-fraud-poc-1782221815.fraud_audit.agent_decisions`
  GROUP BY final_action
),
cases AS (
  SELECT
    final_action,
    COUNT(*) AS case_count,
    MAX(updated_at) AS latest_case_update_at
  FROM `agentic-fraud-poc-1782221815.fraud_audit.fraud_cases`
  GROUP BY final_action
),
actions AS (
  SELECT
    final_action,
    COUNT(*) AS action_event_count,
    MAX(created_at) AS latest_action_event_at
  FROM `agentic-fraud-poc-1782221815.fraud_audit.action_events`
  GROUP BY final_action
)
SELECT
  COALESCE(d.final_action, c.final_action, a.final_action) AS final_action,
  COALESCE(d.decision_count, 0) AS decision_count,
  COALESCE(c.case_count, 0) AS case_count,
  COALESCE(a.action_event_count, 0) AS action_event_count,
  d.latest_decision_at,
  c.latest_case_update_at,
  a.latest_action_event_at,
  CURRENT_TIMESTAMP() AS generated_at
FROM decisions d
FULL OUTER JOIN cases c
  ON d.final_action = c.final_action
FULL OUTER JOIN actions a
  ON COALESCE(d.final_action, c.final_action) = a.final_action;