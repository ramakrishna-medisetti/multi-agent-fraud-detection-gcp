# Week 18: Security Hardening, API Key Rotation, and IAM Review

## Objective

Week 18 strengthens the security posture of the Agentic Fraud Decision API.

The platform already had API Gateway, Secret Manager, and Cloud Run private backend controls from earlier weeks. This week adds repeatable validation, API key rotation, old-key retirement, and IAM review.

## Final Security Architecture

```text
External Client
→ API Gateway
→ Cloud Run private backend
→ Secret Manager API key validation
→ Multi-agent fraud decision workflow
→ BigQuery audit trail