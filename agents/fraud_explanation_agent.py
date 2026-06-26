from pathlib import Path
import subprocess
import sys


REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_TRANSACTION_JSON = REPO_ROOT / "rag" / "output" / "sample_high_risk_transaction.json"
GEMINI_SCRIPT = REPO_ROOT / "rag" / "gemini_fraud_explanation.py"


def main():
    command = [
        sys.executable,
        str(GEMINI_SCRIPT),
        "--transaction-json",
        str(DEFAULT_TRANSACTION_JSON),
        "--top-k",
        "3",
        "--store-bigquery",
    ]

    subprocess.run(command, check=True)


if __name__ == "__main__":
    main()