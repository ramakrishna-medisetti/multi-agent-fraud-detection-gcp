# Week 13: API Security and Access Control

## Objective

Secure the Agentic Fraud Decision API by protecting the `/fraud-decision` endpoint with API key authentication while keeping `/health` publicly accessible for uptime checks.

## Implemented Capabilities

- API key validation for fraud decision requests
- Public health endpoint
- Secret Manager-backed API key
- Cloud Run secret injection
- Unauthorized request handling
- Wrong-key request handling
- Authorized request validation
- BigQuery audit validation
- Secure Cloud Run deployment

## Security Design

The API supports an environment-driven security model:

- `API_AUTH_ENABLED=true` enables API key authentication.
- `API_KEY` is injected into Cloud Run from Google Secret Manager.
- Clients must pass the API key using the `X-API-Key` request header.
- The `/health` endpoint does not require an API key.
- The `/fraud-decision` endpoint requires a valid API key.

## Protected Endpoint

```http
POST /fraud-decision
X-API-Key: <secret-api-key>
Content-Type: application/json