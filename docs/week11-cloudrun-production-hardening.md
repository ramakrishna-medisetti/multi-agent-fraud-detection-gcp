# Week 11: Cloud Run Deployment and Production Hardening

## Objective

Deploy the Agentic Fraud Decision API to Cloud Run and validate that external systems can request fraud decisions through a hosted API endpoint.

## Deployment Flow

FastAPI service
→ Docker image build
→ Artifact Registry push
→ Cloud Run deployment
→ Health endpoint validation
→ Fraud decision API validation
→ BigQuery audit logging

## Implemented Components

- Updated Dockerfile for reproducible container builds
- Added Cloud Build configuration
- Added Cloud Run deployment script
- Added Cloud Run test script
- Generated local RAG index inside Docker image
- Deployed FastAPI service to Cloud Run
- Validated Cloud Run endpoint
- Confirmed BigQuery audit inserts from deployed service

## Cloud Run Service

- Service name: agentic-fraud-decision-api
- Region: us-central1
- Runtime: Cloud Run
- Container registry: Artifact Registry
- Endpoint: Cloud Run HTTPS URL

## Validation Results

The deployed service successfully returned:

- Health status: healthy
- Final action: BLOCK
- Decision confidence: HIGH
- Decision status: APPROVED_FOR_ACTION
- Governance status: PASSED
- Retrieved evidence: AML and fraud case documents
- BigQuery decision insert: Successful

## Business Value

This phase converts the project from a local API into a deployable cloud-native fraud decision service.

External applications, case management systems, payment gateways, or fraud operations platforms can now call the API and receive a governed decision package.

## Production Hardening Checklist

Recommended future enhancements:

- Disable unauthenticated public access
- Add IAM-based authentication
- Add API Gateway
- Add request validation and schema versioning
- Add rate limiting
- Add structured JSON logging
- Add Cloud Monitoring dashboards
- Add Cloud Trace integration
- Add retry handling for BigQuery writes
- Add dead-letter handling for failed decisions
- Add model/policy version tracking
- Add policy evidence citation validation
- Add human-in-the-loop approval workflow
- Add CI/CD pipeline
- Add unit and integration tests
- Add load testing
- Add cost monitoring and budget alerts

## Current Architecture

Transaction request
→ Cloud Run API
→ Multi-Agent Orchestrator
→ Retrieval Agent
→ Analysis Agent
→ Governance Agent
→ Decision Agent
→ BigQuery audit table

## Next Step

Week 12 will focus on observability, structured logging, monitoring dashboards, and enterprise readiness.