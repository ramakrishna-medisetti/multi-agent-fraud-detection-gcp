# Week 17 Incident Response Runbook

## Service

Agentic Fraud Decision API

## Architecture

```text
External Client
→ API Gateway
→ Cloud Run
→ API key validation
→ Multi-agent fraud decision workflow
→ BigQuery audit trail