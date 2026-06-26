# Week 9: Multi-Agent Fraud Workflow

## Objective

Build the first multi-agent workflow for fraud decision intelligence.

This workflow coordinates multiple specialized agents to convert a high-risk fraud prediction into a policy-grounded, explainable, and auditable final decision.

## Architecture Flow

High-risk transaction
→ Retrieval Agent
→ Analysis Agent
→ Governance Agent
→ Decision Agent
→ Final decision package
→ BigQuery audit logging

## Implemented Agents

### Retrieval Agent

Retrieves relevant AML policy and fraud case evidence from the local RAG index created in Week 7.

### Analysis Agent

Analyzes transaction risk signals including:

- Fraud probability
- Risk band
- Transaction amount
- Merchant category
- Country
- Channel

### Governance Agent

Checks whether the decision is:

- Policy-grounded
- Explainable
- Audit-ready

### Decision Agent

Produces the final action:

- ALLOW
- VERIFY
- HUMAN_REVIEW
- BLOCK

### Multi-Agent Orchestrator

Runs the agents in sequence and stores the final decision package in BigQuery.

## Input

- High-risk transaction selected from fraud_semantic.v_fraud_predictions
- Policy and case evidence retrieved from the Week 7 knowledge base

## Output

- Final agent decision
- Risk analysis JSON
- Retrieved evidence JSON
- Governance review JSON
- Final decision JSON
- Agent trace JSON
- BigQuery audit record in fraud_audit.agent_decisions

## Business Value

This workflow demonstrates how multiple AI/data agents can collaborate to support enterprise fraud decisioning. It separates retrieval, risk analysis, governance, and final decisioning into independent agent responsibilities.

This design improves:

- Explainability
- Auditability
- Governance
- Operational transparency
- Human-in-the-loop readiness

## Production Upgrade Path

Future enhancements include:

- Gemini-powered Analysis Agent
- Gemini-powered Governance Agent
- Gemini-powered Decision Agent
- Vertex AI Vector Search
- Vertex AI RAG Engine
- Case management integration
- Analyst approval workflow
- Policy versioning
- Agent evaluation framework
- Cloud Run deployment
- Event-driven orchestration

## Next Step

Week 10 will focus on turning this workflow into an API service so that external systems can request a fraud decision package.