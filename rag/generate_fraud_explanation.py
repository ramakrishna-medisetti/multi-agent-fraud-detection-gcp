from pathlib import Path
import argparse
import json

from retrieve_policy_context import retrieve


OUTPUT_DIR = Path(__file__).resolve().parent / "output"
OUTPUT_FILE = OUTPUT_DIR / "fraud_explanation_sample.md"


def load_transaction(transaction_json_path: str):
    path = Path(transaction_json_path)

    if not path.exists():
        raise FileNotFoundError(f"Transaction JSON file not found: {path}")

    payload = json.loads(path.read_text(encoding="utf-8"))

    if isinstance(payload, list):
        if not payload:
            raise ValueError("Transaction JSON file contains an empty list.")
        return payload[0]

    return payload


def build_retrieval_query(transaction: dict) -> str:
    return (
        f"{transaction.get('merchant_category', '')} transaction "
        f"amount {transaction.get('amount', '')} "
        f"country {transaction.get('country', '')} "
        f"channel {transaction.get('channel', '')} "
        f"fraud probability {transaction.get('fraud_probability', '')} "
        f"recommended action {transaction.get('recommended_action', '')}"
    )


def generate_explanation(transaction: dict, contexts: list):
    context_summary = "\n\n".join(
        [
            f"### Retrieved Evidence {item['rank']}: {item['title']}\n"
            f"- Document ID: {item['document_id']}\n"
            f"- Retrieval Score: {item['score']:.4f}\n"
            f"- Source: {item['source_path']}\n\n"
            f"{item['text']}"
            for item in contexts
        ]
    )

    explanation = f"""# Policy-Grounded Fraud Explanation

## Transaction Summary

- Transaction ID: {transaction.get('transaction_id')}
- Customer ID: {transaction.get('customer_id')}
- Merchant Category: {transaction.get('merchant_category')}
- Amount: {transaction.get('amount')} {transaction.get('currency')}
- Country: {transaction.get('country')}
- Channel: {transaction.get('channel')}
- Fraud Probability: {transaction.get('fraud_probability')}
- Predicted Risk Band: {transaction.get('predicted_risk_band')}
- Recommended Action: {transaction.get('recommended_action')}

## Explanation

This transaction was flagged because the predictive fraud model assigned a high fraud probability and the transaction characteristics align with known fraud and AML risk indicators.

Key contributing factors include:

- Merchant category risk: {transaction.get('merchant_category')}
- Geographic risk indicator: {transaction.get('country')}
- Channel risk indicator: {transaction.get('channel')}
- High model confidence: {transaction.get('fraud_probability')}
- Recommended operational action: {transaction.get('recommended_action')}

## Retrieved Policy and Case Context

{context_summary}

## Final Decision Support Summary

The recommended action is **{transaction.get('recommended_action')}** because the transaction risk profile is supported by both model output and retrieved policy/case evidence.

This explanation is suitable for fraud analyst review, governance audit, and future agentic decision workflows.
"""

    return explanation


def main():
    parser = argparse.ArgumentParser(description="Generate policy-grounded fraud explanation.")
    parser.add_argument(
        "--transaction-json",
        required=True,
        help="Path to JSON file containing a high-risk transaction"
    )
    parser.add_argument("--top-k", type=int, default=3)
    args = parser.parse_args()

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    transaction = load_transaction(args.transaction_json)
    query = build_retrieval_query(transaction)

    contexts = retrieve(query=query, top_k=args.top_k)

    explanation = generate_explanation(transaction, contexts)
    OUTPUT_FILE.write_text(explanation, encoding="utf-8")

    print("Fraud explanation generated.")
    print(f"Output file: {OUTPUT_FILE}")
    print("\n" + explanation)


if __name__ == "__main__":
    main()