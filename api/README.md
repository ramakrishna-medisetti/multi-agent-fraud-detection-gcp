# Agentic Fraud Decision API

This API exposes the multi-agent fraud decision workflow as a REST service.

## Endpoints

### GET /health

Checks whether the API service is running.

### POST /fraud-decision

Accepts a transaction payload and returns a final fraud decision.

## Request Example

```json
{
  "transaction": {
    "transaction_id": "TXN-123",
    "customer_id": "CUST-123",
    "merchant_category": "CRYPTO",
    "amount": 240443.5,
    "currency": "GBP",
    "country": "IR",
    "channel": "ECOM",
    "fraud_probability": 0.9958,
    "predicted_risk_band": "CRITICAL",
    "recommended_action": "BLOCK"
  },
  "top_k": 3,
  "store_bigquery": true
}