from pathlib import Path
from datetime import datetime, timezone
import argparse
import json
import os
import uuid

from google.cloud import bigquery

from agent_state import AgentState
from retrieval_agent import RetrievalAgent
from analysis_agent import AnalysisAgent
from governance_agent import GovernanceAgent
from decision_agent import DecisionAgent


REPO_ROOT = Path(__file__).resolve().parents[1]
OUTPUT_DIR = REPO_ROOT / "rag" / "output"

PROJECT_ID = os.getenv("PROJECT_ID", "agentic-fraud-poc-1782221815")
BQ_TABLE_ID = f"{PROJECT_ID}.fraud_audit.agent_decisions"


def load_transaction(transaction_json_path: str) -> dict:
    path = Path(transaction_json_path)

    if not path.exists():
        raise FileNotFoundError(f"Transaction JSON file not found: {path}")

    payload = json.loads(path.read_text(encoding="utf-8"))

    if isinstance(payload, list):
        if not payload:
            raise ValueError("Transaction JSON contains an empty list.")
        return payload[0]

    return payload


def to_float(value):
    if value is None:
        return None
    return float(value)


def run_multi_agent_workflow(transaction: dict, top_k: int = 3) -> AgentState:
    state = AgentState(transaction=transaction)

    agents = [
        RetrievalAgent(),
        AnalysisAgent(),
        GovernanceAgent(),
        DecisionAgent(),
    ]

    for agent in agents:
        state = agent.run(state) if agent.name != "Retrieval Agent" else agent.run(state, top_k=top_k)

    return state


def store_decision_in_bigquery(state: AgentState) -> str:
    transaction = state.transaction
    final_decision = state.final_decision

    decision_id = str(uuid.uuid4())

    row = {
        "decision_id": decision_id,
        "transaction_id": transaction.get("transaction_id"),
        "customer_id": transaction.get("customer_id"),
        "merchant_category": transaction.get("merchant_category"),
        "amount": to_float(transaction.get("amount")),
        "currency": transaction.get("currency"),
        "country": transaction.get("country"),
        "channel": transaction.get("channel"),
        "fraud_probability": to_float(transaction.get("fraud_probability")),
        "predicted_risk_band": transaction.get("predicted_risk_band"),
        "recommended_action": transaction.get("recommended_action"),
        "final_action": final_decision.get("final_action"),
        "decision_confidence": final_decision.get("decision_confidence"),
        "decision_status": final_decision.get("decision_status"),
        "risk_analysis_json": json.dumps(state.risk_analysis),
        "retrieved_evidence_json": json.dumps(state.retrieval_results),
        "governance_review_json": json.dumps(state.governance_review),
        "final_decision_json": json.dumps(state.final_decision),
        "agent_trace_json": json.dumps(state.agent_trace),
        "created_at": datetime.now(timezone.utc).isoformat(),
    }

    client = bigquery.Client(project=PROJECT_ID)
    errors = client.insert_rows_json(BQ_TABLE_ID, [row])

    if errors:
        raise RuntimeError(f"BigQuery insert failed: {errors}")

    return decision_id


def write_output(state: AgentState) -> Path:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    output_file = OUTPUT_DIR / "multi_agent_decision_result.json"
    output_file.write_text(json.dumps(state.to_dict(), indent=2), encoding="utf-8")

    return output_file


def print_summary(state: AgentState, decision_id: str | None, output_file: Path):
    transaction = state.transaction
    final_decision = state.final_decision
    governance_review = state.governance_review
    risk_analysis = state.risk_analysis

    print("\nMulti-agent fraud workflow completed.")
    print("=" * 80)
    print(f"Transaction ID      : {transaction.get('transaction_id')}")
    print(f"Fraud Probability   : {transaction.get('fraud_probability')}")
    print(f"Risk Band           : {transaction.get('predicted_risk_band')}")
    print(f"Model Recommendation: {transaction.get('recommended_action')}")
    print(f"Final Action        : {final_decision.get('final_action')}")
    print(f"Decision Confidence : {final_decision.get('decision_confidence')}")
    print(f"Decision Status     : {final_decision.get('decision_status')}")
    print(f"Risk Signals        : {risk_analysis.get('risk_signals')}")
    print(f"Governance Status   : {governance_review.get('governance_status')}")
    print(f"Output File         : {output_file}")

    if decision_id:
        print(f"Stored in BigQuery  : {decision_id}")

    print("=" * 80)


def main():
    parser = argparse.ArgumentParser(
        description="Run multi-agent fraud decision workflow."
    )
    parser.add_argument(
        "--transaction-json",
        required=True,
        help="Path to JSON file containing high-risk transaction.",
    )
    parser.add_argument("--top-k", type=int, default=3)
    parser.add_argument(
        "--store-bigquery",
        action="store_true",
        help="Store final agent decision in BigQuery audit table.",
    )

    args = parser.parse_args()

    transaction = load_transaction(args.transaction_json)
    state = run_multi_agent_workflow(transaction=transaction, top_k=args.top_k)

    output_file = write_output(state)

    decision_id = None
    if args.store_bigquery:
        decision_id = store_decision_in_bigquery(state)

    print_summary(state=state, decision_id=decision_id, output_file=output_file)


if __name__ == "__main__":
    main()