from pathlib import Path
import os
import sys
from typing import Optional

from fastapi import FastAPI, HTTPException

from api.schemas import FraudDecisionRequest, FraudDecisionResponse, HealthResponse


REPO_ROOT = Path(__file__).resolve().parents[1]
AGENTS_DIR = REPO_ROOT / "agents"

if str(AGENTS_DIR) not in sys.path:
    sys.path.insert(0, str(AGENTS_DIR))

from multi_agent_orchestrator import (  # noqa: E402
    run_multi_agent_workflow,
    store_decision_in_bigquery,
)


PROJECT_ID = os.getenv("PROJECT_ID", "agentic-fraud-poc-1782221815")
SERVICE_VERSION = "v1.0"


app = FastAPI(
    title="Agentic Fraud Decision API",
    description="API service for multi-agent fraud decision intelligence.",
    version=SERVICE_VERSION,
)


@app.get("/health", response_model=HealthResponse)
def health_check():
    return HealthResponse(
        status="healthy",
        service="agentic-fraud-decision-api",
        version=SERVICE_VERSION,
    )


@app.post("/fraud-decision", response_model=FraudDecisionResponse)
def fraud_decision(request: FraudDecisionRequest):
    try:
        state = run_multi_agent_workflow(
            transaction=request.transaction,
            top_k=request.top_k,
        )

        decision_id: Optional[str] = None

        if request.store_bigquery:
            decision_id = store_decision_in_bigquery(state)

        retrieved_document_ids = [
            item.get("document_id")
            for item in state.retrieval_results
            if item.get("document_id")
        ]

        return FraudDecisionResponse(
            transaction_id=state.transaction.get("transaction_id"),
            final_action=state.final_decision.get("final_action"),
            decision_confidence=state.final_decision.get("decision_confidence"),
            decision_status=state.final_decision.get("decision_status"),
            governance_status=state.governance_review.get("governance_status"),
            risk_signals=state.risk_analysis.get("risk_signals", []),
            retrieved_document_ids=retrieved_document_ids,
            decision_rationale=state.final_decision.get("rationale"),
            decision_id=decision_id,
            agent_trace=state.agent_trace,
        )

    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Fraud decision workflow failed: {exc}",
        ) from exc