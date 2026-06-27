from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field


class FraudDecisionRequest(BaseModel):
    transaction: Dict[str, Any] = Field(
        ...,
        description="Transaction payload to evaluate."
    )
    top_k: int = Field(
        default=3,
        description="Number of policy/case evidence chunks to retrieve."
    )
    store_bigquery: bool = Field(
        default=True,
        description="Whether to store final decision in BigQuery."
    )


class FraudDecisionResponse(BaseModel):
    request_id: Optional[str]
    transaction_id: Optional[str]
    final_action: Optional[str]
    decision_confidence: Optional[str]
    decision_status: Optional[str]
    governance_status: Optional[str]
    risk_signals: List[str]
    retrieved_document_ids: List[str]
    decision_rationale: Optional[str]
    decision_id: Optional[str]
    agent_trace: List[Dict[str, Any]]


class HealthResponse(BaseModel):
    status: str
    service: str
    version: str