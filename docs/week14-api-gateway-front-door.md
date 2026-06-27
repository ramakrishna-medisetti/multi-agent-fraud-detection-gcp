# Week 14: API Gateway Enterprise Front Door

## Objective

Add Google Cloud API Gateway in front of the secured Cloud Run fraud decision API.

The goal is to expose an enterprise API front door while preventing direct public access to Cloud Run.

## Final Architecture

External clients call API Gateway.

API Gateway invokes the Cloud Run backend using a dedicated service account.

Cloud Run validates the application-level API key through the `X-API-Key` header.

Authorized fraud decision requests are processed by the multi-agent workflow and written to BigQuery audit tables.

```text
External Client
→ API Gateway
→ Cloud Run secured API
→ Secret Manager API key validation
→ Multi-agent fraud workflow
→ BigQuery audit trail