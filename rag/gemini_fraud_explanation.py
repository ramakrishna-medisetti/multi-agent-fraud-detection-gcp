from pathlib import Path
from datetime import datetime, timezone
import argparse
import json
import os
import uuid

from google import genai
from google.cloud import bigquery

from retrieve_policy_context import retrieve


REPO_ROOT = Path(__file__).resolve().parents[1]
OUTPUT_DIR = REPO_ROOT / "rag" / "output"

DEFAULT_PROMPT_TEMPLATE = (
    REPO_ROOT / "agents" / "prompt_templates" / "fraud_explanation_prompt.md"
)

PROJECT_ID = os.getenv("PROJECT_ID", "agentic-fraud-poc-1782221815")
REGION = os.getenv("REGION", "global")
MODEL_NAME = os.getenv("GEMINI_MODEL", "gemini-2.5-flash")

BQ_TABLE_ID = f"{PROJECT_ID}.fraud_audit.agent_explanations"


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


def build_retrieval_query(transaction: dict) -> str:
    return (
        f"{transaction.get('merchant_category', '')} transaction "
        f"amount {transaction.get('amount', '')} {transaction.get('currency', '')} "
        f"country {transaction.get('country', '')} "
        f"channel {transaction.get('channel', '')} "
        f"fraud probability {transaction.get('fraud_probability', '')} "
        f"recommended action {transaction.get('recommended_action', '')}"
    )


def format_retrieved_evidence(contexts: list) -> str:
    evidence_blocks = []

    for item in contexts:
        evidence_blocks.append(
            f"Evidence Rank: {item['rank']}\n"
            f"Document ID: {item['document_id']}\n"
            f"Title: {item['title']}\n"
            f"Retrieval Score: {item['score']:.4f}\n"
            f"Source: {item['source_path']}\n"
            f"Evidence Text:\n{item['text']}\n"
        )

    return "\n---\n".join(evidence_blocks)


def build_prompt(transaction: dict, contexts: list, template_path: Path) -> str:
    template = template_path.read_text(encoding="utf-8")

    return template.format(
        transaction_json=json.dumps(transaction, indent=2),
        retrieved_evidence=format_retrieved_evidence(contexts),
    )


def generate_gemini_explanation(prompt: str) -> str:
    client = genai.Client(
        vertexai=True,
        project=PROJECT_ID,
        location=REGION,
    )

    response = client.models.generate_content(
        model=MODEL_NAME,
        contents=prompt,
    )

    return response.text


def to_float(value):
    if value is None:
        return None
    return float(value)


def store_explanation_in_bigquery(
    transaction: dict,
    contexts: list,
    prompt: str,
    explanation_text: str,
) -> str:
    explanation_id = str(uuid.uuid4())

    row = {
        "explanation_id": explanation_id,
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
        "agent_name": "Gemini Fraud Explanation Agent",
        "agent_version": "v1.0",
        "model_name": MODEL_NAME,
        "retrieved_evidence_json": json.dumps(contexts),
        "prompt_text": prompt,
        "explanation_text": explanation_text,
        "created_at": datetime.now(timezone.utc).isoformat(),
    }

    client = bigquery.Client(project=PROJECT_ID)
    errors = client.insert_rows_json(BQ_TABLE_ID, [row])

    if errors:
        raise RuntimeError(f"BigQuery insert failed: {errors}")

    return explanation_id


def write_outputs(transaction: dict, contexts: list, prompt: str, explanation_text: str):
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    markdown_file = OUTPUT_DIR / "gemini_fraud_explanation.md"
    json_file = OUTPUT_DIR / "gemini_agent_result.json"

    markdown_file.write_text(explanation_text, encoding="utf-8")

    result = {
        "transaction": transaction,
        "model_name": MODEL_NAME,
        "retrieved_evidence": contexts,
        "prompt": prompt,
        "explanation_text": explanation_text,
        "created_at": datetime.now(timezone.utc).isoformat(),
    }

    json_file.write_text(json.dumps(result, indent=2), encoding="utf-8")

    return markdown_file, json_file


def main():
    parser = argparse.ArgumentParser(
        description="Generate Gemini-powered fraud explanation."
    )
    parser.add_argument(
        "--transaction-json",
        required=True,
        help="Path to JSON file containing high-risk transaction."
    )
    parser.add_argument(
        "--prompt-template",
        default=str(DEFAULT_PROMPT_TEMPLATE),
        help="Prompt template path."
    )
    parser.add_argument("--top-k", type=int, default=3)
    parser.add_argument(
        "--store-bigquery",
        action="store_true",
        help="Store generated explanation in BigQuery audit table."
    )

    args = parser.parse_args()

    transaction = load_transaction(args.transaction_json)
    retrieval_query = build_retrieval_query(transaction)
    contexts = retrieve(query=retrieval_query, top_k=args.top_k)

    prompt = build_prompt(
        transaction=transaction,
        contexts=contexts,
        template_path=Path(args.prompt_template),
    )

    explanation_text = generate_gemini_explanation(prompt)

    markdown_file, json_file = write_outputs(
        transaction=transaction,
        contexts=contexts,
        prompt=prompt,
        explanation_text=explanation_text,
    )

    print("Gemini fraud explanation generated.")
    print(f"Markdown output: {markdown_file}")
    print(f"JSON output    : {json_file}")

    if args.store_bigquery:
        explanation_id = store_explanation_in_bigquery(
            transaction=transaction,
            contexts=contexts,
            prompt=prompt,
            explanation_text=explanation_text,
        )
        print(f"Stored in BigQuery with explanation_id: {explanation_id}")

    print("\n" + explanation_text)


if __name__ == "__main__":
    main()