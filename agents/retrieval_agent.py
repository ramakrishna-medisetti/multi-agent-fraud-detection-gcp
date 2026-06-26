from pathlib import Path
import sys

from agent_state import AgentState


REPO_ROOT = Path(__file__).resolve().parents[1]
RAG_DIR = REPO_ROOT / "rag"

if str(RAG_DIR) not in sys.path:
    sys.path.insert(0, str(RAG_DIR))

from retrieve_policy_context import retrieve


class RetrievalAgent:
    name = "Retrieval Agent"

    def build_query(self, transaction: dict) -> str:
        return (
            f"{transaction.get('merchant_category', '')} transaction "
            f"amount {transaction.get('amount', '')} {transaction.get('currency', '')} "
            f"country {transaction.get('country', '')} "
            f"channel {transaction.get('channel', '')} "
            f"fraud probability {transaction.get('fraud_probability', '')} "
            f"recommended action {transaction.get('recommended_action', '')}"
        )

    def run(self, state: AgentState, top_k: int = 3) -> AgentState:
        query = self.build_query(state.transaction)
        results = retrieve(query=query, top_k=top_k)

        state.retrieval_results = results
        state.add_trace(
            self.name,
            "COMPLETED",
            {
                "query": query,
                "retrieved_chunks": len(results),
                "top_documents": [item.get("document_id") for item in results],
            },
        )

        return state