# Week 3: Dataflow Streaming Pipeline

## Objective

Read real-time transaction events from Pub/Sub, validate and transform the payload, and write valid transaction records into BigQuery.

## Flow

Pub/Sub transactions-subscription
→ Dataflow Streaming Pipeline
→ JSON Parsing and Validation
→ BigQuery fraud_raw.transactions_raw
→ Invalid Records to transactions-dlq-topic

## Implemented Capabilities

- Apache Beam streaming pipeline
- Pub/Sub subscription read
- JSON parsing
- Required-field validation
- Timestamp normalization
- BigQuery streaming inserts
- DLQ routing for invalid records
- Cost-controlled Dataflow execution

## Validation Result

The pipeline successfully processed synthetic transaction events and inserted records into:

agentic-fraud-poc-1782221815.fraud_raw.transactions_raw

## Cost Control

Streaming jobs must be cancelled after testing to avoid unnecessary free-trial usage.
