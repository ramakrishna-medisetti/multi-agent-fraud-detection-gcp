# Week 2: Synthetic Transaction Generator and Pub/Sub Publishing

## Objective

Build the first working event stream for the Multi-Agentic Fraud Detection Platform.

## Flow

Synthetic Transaction Generator
→ Pub/Sub transactions-topic
→ transactions-subscription
→ Ready for Dataflow processing

## Implemented Components

- Python transaction generator
- Config-driven event publisher
- Suspicious fraud pattern simulation
- Pub/Sub message publishing
- Raw BigQuery transaction table DDL

## Fraud Patterns Simulated

- High transaction amount
- High-risk country
- High-risk merchant category
- Suspicious transaction flag

## Validation Command

```bash
gcloud pubsub subscriptions pull transactions-subscription --limit=5 --auto-ack
```

## Next Step

Week 3 will build the Dataflow streaming pipeline to read from Pub/Sub, validate transactions, enrich transactions, and write them into BigQuery.
