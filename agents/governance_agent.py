from agent_state import AgentState


class GovernanceAgent:
    name = "Governance Agent"

    def run(self, state: AgentState) -> AgentState:
        retrieval_results = state.retrieval_results
        risk_analysis = state.risk_analysis

        issues = []

        has_retrieved_evidence = len(retrieval_results) > 0
        has_risk_signals = risk_analysis.get("risk_signal_count", 0) > 0
        has_transaction_id = bool(state.transaction.get("transaction_id"))
        has_recommended_action = bool(state.transaction.get("recommended_action"))

        retrieved_document_ids = [
            item.get("document_id") for item in retrieval_results
        ]

        if not has_retrieved_evidence:
            issues.append("No policy or case evidence retrieved.")

        if not has_risk_signals:
            issues.append("No risk signals identified by analysis agent.")

        if not has_transaction_id:
            issues.append("Transaction ID is missing.")

        if not has_recommended_action:
            issues.append("Recommended action is missing.")

        policy_grounded = has_retrieved_evidence
        explainable = has_risk_signals and has_recommended_action
        audit_ready = (
            has_transaction_id
            and has_retrieved_evidence
            and has_risk_signals
            and has_recommended_action
        )

        governance_status = "PASSED" if audit_ready else "REVIEW_REQUIRED"

        governance_review = {
            "policy_grounded": policy_grounded,
            "explainable": explainable,
            "audit_ready": audit_ready,
            "governance_status": governance_status,
            "retrieved_document_count": len(retrieval_results),
            "retrieved_document_ids": retrieved_document_ids,
            "issues": issues,
            "governance_summary": (
                "Decision is policy-grounded, explainable, and audit-ready."
                if audit_ready
                else "Decision requires additional review before automated action."
            ),
        }

        state.governance_review = governance_review

        state.add_trace(
            self.name,
            "COMPLETED",
            {
                "governance_status": governance_status,
                "policy_grounded": policy_grounded,
                "explainable": explainable,
                "audit_ready": audit_ready,
                "issues": issues,
            },
        )

        return state