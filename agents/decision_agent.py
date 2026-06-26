from agent_state import AgentState


class DecisionAgent:
    name = "Decision Agent"

    def to_float(self, value):
        if value is None:
            return 0.0
        return float(value)

    def run(self, state: AgentState) -> AgentState:
        transaction = state.transaction
        risk_analysis = state.risk_analysis
        governance_review = state.governance_review

        fraud_probability = self.to_float(transaction.get("fraud_probability"))
        recommended_action = transaction.get("recommended_action")
        risk_signals = risk_analysis.get("risk_signals", [])
        audit_ready = governance_review.get("audit_ready", False)

        if not audit_ready:
            final_action = "HUMAN_REVIEW"
            decision_confidence = "LOW"
            decision_status = "REVIEW_REQUIRED"
            rationale = "Governance checks did not fully pass, so human review is required."

        elif fraud_probability >= 0.85:
            final_action = "BLOCK"
            decision_confidence = "HIGH"
            decision_status = "APPROVED_FOR_ACTION"
            rationale = "Fraud probability is very high and governance checks passed."

        elif fraud_probability >= 0.60:
            final_action = "VERIFY"
            decision_confidence = "MEDIUM"
            decision_status = "APPROVED_FOR_ACTION"
            rationale = "Fraud probability is elevated and customer verification is required."

        elif fraud_probability >= 0.40:
            final_action = "HUMAN_REVIEW"
            decision_confidence = "MEDIUM"
            decision_status = "REVIEW_REQUIRED"
            rationale = "Fraud probability is moderate and requires analyst review."

        else:
            final_action = "ALLOW"
            decision_confidence = "HIGH"
            decision_status = "APPROVED_FOR_ACTION"
            rationale = "Fraud probability is low and no blocking action is required."

        final_decision = {
            "model_recommended_action": recommended_action,
            "final_action": final_action,
            "decision_confidence": decision_confidence,
            "decision_status": decision_status,
            "rationale": rationale,
            "risk_signals_used": risk_signals,
            "governance_status": governance_review.get("governance_status"),
        }

        state.final_decision = final_decision

        state.add_trace(
            self.name,
            "COMPLETED",
            {
                "final_action": final_action,
                "decision_confidence": decision_confidence,
                "decision_status": decision_status,
            },
        )

        return state