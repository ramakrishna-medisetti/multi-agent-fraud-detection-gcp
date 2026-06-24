import json
import time
from pathlib import Path

import yaml
from google.cloud import pubsub_v1

from transaction_generator import generate_transaction


def load_config() -> dict:
    config_path = Path(__file__).resolve().parents[1] / "config" / "config.yaml"
    with open(config_path, "r", encoding="utf-8") as file:
        return yaml.safe_load(file)


def publish_transactions() -> None:
    config = load_config()

    project_id = config["project_id"]
    topic_id = config["topic_id"]
    event_count = int(config.get("event_count", 10))
    sleep_seconds = float(config.get("sleep_seconds", 0.2))

    publisher = pubsub_v1.PublisherClient()
    topic_path = publisher.topic_path(project_id, topic_id)

    print(f"Publishing {event_count} transactions to {topic_path}")

    for index in range(event_count):
        transaction = generate_transaction()
        payload = json.dumps(transaction).encode("utf-8")

        future = publisher.publish(
            topic_path,
            payload,
            source="synthetic-generator",
            event_type="bank_transaction",
        )

        message_id = future.result(timeout=30)

        print(
            f"[{index + 1}/{event_count}] Published message_id={message_id} "
            f"transaction_id={transaction['transaction_id']} "
            f"risk_hint={transaction['risk_hint']}"
        )

        time.sleep(sleep_seconds)

    print("Publishing completed successfully.")


if __name__ == "__main__":
    publish_transactions()
