import argparse
import json
import logging
from datetime import datetime, timezone
from typing import Any, Dict

import apache_beam as beam
from apache_beam import pvalue
from apache_beam.options.pipeline_options import PipelineOptions, SetupOptions, StandardOptions


TABLE_SCHEMA = {
    "fields": [
        {"name": "transaction_id", "type": "STRING", "mode": "REQUIRED"},
        {"name": "customer_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "account_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "card_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "merchant_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "merchant_category", "type": "STRING", "mode": "NULLABLE"},
        {"name": "amount", "type": "NUMERIC", "mode": "NULLABLE"},
        {"name": "currency", "type": "STRING", "mode": "NULLABLE"},
        {"name": "country", "type": "STRING", "mode": "NULLABLE"},
        {"name": "device_id", "type": "STRING", "mode": "NULLABLE"},
        {"name": "channel", "type": "STRING", "mode": "NULLABLE"},
        {"name": "event_time", "type": "TIMESTAMP", "mode": "NULLABLE"},
        {"name": "is_suspicious_pattern", "type": "BOOLEAN", "mode": "NULLABLE"},
        {"name": "risk_hint", "type": "STRING", "mode": "NULLABLE"},
        {"name": "ingestion_time", "type": "TIMESTAMP", "mode": "NULLABLE"},
    ]
}

REQUIRED_FIELDS = [
    "transaction_id",
    "customer_id",
    "merchant_id",
    "amount",
    "currency",
    "country",
    "event_time",
]


def normalize_timestamp(value: str) -> str:
    if not value:
        raise ValueError("event_time is missing")

    cleaned = value.replace("Z", "+00:00")
    parsed = datetime.fromisoformat(cleaned)

    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)

    return parsed.astimezone(timezone.utc).strftime("%Y-%m-%d %H:%M:%S.%f UTC")


def build_invalid_record(raw_payload: str, error_message: str) -> bytes:
    invalid_record = {
        "raw_payload": raw_payload,
        "error_message": error_message,
        "error_time": datetime.now(timezone.utc).isoformat(),
        "pipeline_stage": "parse_validate_transform",
    }
    return json.dumps(invalid_record).encode("utf-8")


class ParseValidateTransform(beam.DoFn):
    def process(self, message: bytes):
        raw_payload = message.decode("utf-8")

        try:
            record = json.loads(raw_payload)

            missing_fields = [
                field for field in REQUIRED_FIELDS
                if field not in record or record[field] in [None, ""]
            ]

            if missing_fields:
                raise ValueError(f"Missing required fields: {missing_fields}")

            transformed_record: Dict[str, Any] = {
                "transaction_id": str(record["transaction_id"]),
                "customer_id": str(record.get("customer_id", "")),
                "account_id": str(record.get("account_id", "")),
                "card_id": str(record.get("card_id", "")),
                "merchant_id": str(record.get("merchant_id", "")),
                "merchant_category": str(record.get("merchant_category", "")),
                "amount": str(record.get("amount", "0")),
                "currency": str(record.get("currency", "")),
                "country": str(record.get("country", "")),
                "device_id": str(record.get("device_id", "")),
                "channel": str(record.get("channel", "")),
                "event_time": normalize_timestamp(record["event_time"]),
                "is_suspicious_pattern": bool(record.get("is_suspicious_pattern", False)),
                "risk_hint": str(record.get("risk_hint", "")),
                "ingestion_time": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S.%f UTC"),
            }

            yield transformed_record

        except Exception as exc:
            logging.exception("Invalid transaction record")
            yield pvalue.TaggedOutput(
                "invalid_records",
                build_invalid_record(raw_payload, str(exc))
            )


def run(argv=None):
    parser = argparse.ArgumentParser()

    parser.add_argument("--input_subscription", required=True)
    parser.add_argument("--output_table", required=True)
    parser.add_argument("--dlq_topic", required=True)

    known_args, pipeline_args = parser.parse_known_args(argv)

    pipeline_options = PipelineOptions(pipeline_args)
    pipeline_options.view_as(StandardOptions).streaming = True
    pipeline_options.view_as(SetupOptions).save_main_session = True

    with beam.Pipeline(options=pipeline_options) as pipeline:
        parsed = (
            pipeline
            | "Read from PubSub" >> beam.io.ReadFromPubSub(
                subscription=known_args.input_subscription
            )
            | "Parse Validate Transform" >> beam.ParDo(
                ParseValidateTransform()
            ).with_outputs("invalid_records", main="valid_records")
        )

        (
            parsed.valid_records
            | "Write Valid Records to BigQuery" >> beam.io.WriteToBigQuery(
                table=known_args.output_table,
                schema=TABLE_SCHEMA,
                write_disposition=beam.io.BigQueryDisposition.WRITE_APPEND,
                create_disposition=beam.io.BigQueryDisposition.CREATE_NEVER,
                method=beam.io.WriteToBigQuery.Method.STREAMING_INSERTS,
            )
        )

        (
            parsed.invalid_records
            | "Write Invalid Records to DLQ" >> beam.io.WriteToPubSub(
                topic=known_args.dlq_topic
            )
        )


if __name__ == "__main__":
    logging.getLogger().setLevel(logging.INFO)
    run()
