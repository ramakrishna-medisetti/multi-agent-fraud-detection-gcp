from pathlib import Path
import os
import sys
import time
import uuid
from typing import Optional

from fastapi import Depends, FastAPI, HTTPException, Request

from api.logging_utils import get_json_logger, log_event
from api.schemas import FraudDecisionRequest, FraudDecisionResponse, HealthResponse
from api.security import verify_api_key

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

logger = get_json_logger("fraud_decision_api")


app = FastAPI(
    title="Agentic Fraud Decision API",
    description="API service for multi-agent fraud decision intelligence.",
    version=SERVICE_VERSION,
)


@app.middleware("http")
async def request_logging_middleware(request: Request, call_next):
    request_id = request.headers.get("X-Request-ID", str(uuid.uuid4()))
    request.state.request_id = request_id

    start_time = time.time()

    response = await call_next(request)

    latency_ms = round((time.time() - start_time) * 1000, 2)
    response.headers["X-Request-ID"] = request_id

    log_event(
        logger=logger,
        message="api_request_completed",
        request_id=request_id,
        latency_ms=latency_ms,
    )

    return response


@app.get("/health", response_model=HealthResponse)
def health_check():
    return HealthResponse(
        status="healthy",
        service="agentic-fraud-decision-api",
        version=SERVICE_VERSION,
    )


@app.post("/fraud-decision", response_model=FraudDecisionResponse)
def fraud_decision(
    payload: FraudDecisionRequest,
    http_request: Request,
    _: None = Depends(verify_api_key),
):
    request_id = getattr(http_request.state, "request_id", str(uuid.uuid4()))
    transaction_id = payload.transaction.get("transaction_id")
    start_time = time.time()

    log_event(
        logger=logger,
        message="fraud_decision_started",
        request_id=request_id,
        transaction_id=transaction_id,
    )

    try:
        state = run_multi_agent_workflow(
            transaction=payload.transaction,
            top_k=payload.top_k,
        )

        decision_id: Optional[str] = None

        if payload.store_bigquery:
            decision_id = store_decision_in_bigquery(state)

        retrieved_document_ids = [
            item.get("document_id")
            for item in state.retrieval_results
            if item.get("document_id")
        ]

        response = FraudDecisionResponse(
            request_id=request_id,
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

        latency_ms = round((time.time() - start_time) * 1000, 2)

        log_event(
            logger=logger,
            message="fraud_decision_completed",
            request_id=request_id,
            transaction_id=transaction_id,
            final_action=response.final_action,
            decision_status=response.decision_status,
            latency_ms=latency_ms,
        )

        return response

    except Exception as exc:
        latency_ms = round((time.time() - start_time) * 1000, 2)

        log_event(
            logger=logger,
            message=f"fraud_decision_failed: {str(exc)}",
            severity="ERROR",
            request_id=request_id,
            transaction_id=transaction_id,
            latency_ms=latency_ms,
        )

        raise HTTPException(
            status_code=500,
            detail={
                "request_id": request_id,
                "message": "Fraud decision workflow failed.",
                "error": str(exc),
            },
        ) from exc