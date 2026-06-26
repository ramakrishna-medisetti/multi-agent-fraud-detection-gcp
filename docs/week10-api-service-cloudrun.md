# Week 10: API Service and Cloud Run Deployment

## Objective

Expose the multi-agent fraud decision workflow as a REST API service.

## Architecture Flow

External system
→ POST /fraud-decision
→ FastAPI service
→ Multi-agent orchestrator
→ Retrieval Agent
→ Analysis Agent
→ Governance Agent
→ Decision Agent
→ BigQuery audit logging
→ JSON response

## Implemented Components

- FastAPI application
- Request and response schemas
- Health endpoint
- Fraud decision endpoint
- Dockerfile
- Cloud Run deployment script
- Local API test flow

## API Endpoints

### GET /health

Returns API health status.

### POST /fraud-decision

Accepts transaction JSON and returns a final fraud decision package.

## Response Includes

- Transaction ID
- Final action
- Decision confidence
- Decision status
- Governance status
- Risk signals
- Retrieved document IDs
- Decision rationale
- BigQuery decision ID
- Agent trace

## Validation Result

The API successfully returned:

- Final Action: BLOCK
- Decision Confidence: HIGH
- Decision Status: APPROVED_FOR_ACTION
- Governance Status: PASSED
- Retrieved Evidence: AML and fraud case documents
- BigQuery insert: Successful

## Business Value

This converts the project from a local multi-agent workflow into an API-ready decision intelligence service.

External systems such as payment gateways, fraud operations tools, case management systems, or banking applications can now request a fraud decision package programmatically.

## Production Upgrade Path

Future enhancements include:

- Cloud Run deployment
- Authentication and IAM
- API Gateway
- Request validation and schema enforcement
- Rate limiting
- Observability and structured logging
- Cloud Trace integration
- Error handling and retries
- Pub/Sub event-driven invocation
- Human-in-the-loop case creation

## Next Step

Week 11 will focus on production hardening, observability, and deployment readiness.