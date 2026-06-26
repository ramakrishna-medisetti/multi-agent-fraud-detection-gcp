# Week 8: Gemini Fraud Explanation Agent

## Objective

Build a Gemini-powered fraud explanation agent that converts fraud model predictions and retrieved policy evidence into analyst-ready explanations.

## Flow

High-risk transaction
→ Local RAG retrieval
→ Prompt construction
→ Gemini explanation generation
→ BigQuery audit storage

## Implemented Components

- Gemini fraud explanation prompt template
- Gemini fraud explanation generation script
- Fraud explanation agent wrapper
- BigQuery audit table for agent explanations
- Validation SQL queries

## Input

- High-risk transaction from fraud_semantic.v_fraud_predictions
- Retrieved AML policy and fraud case evidence from Week 7 local RAG index

## Output

- Gemini-generated fraud explanation
- Markdown explanation artifact
- JSON explanation artifact
- BigQuery audit record

## Model Used

- gemini-2.5-flash
- Location: global

## Business Value

This agent improves explainability by connecting machine learning predictions with policy-grounded reasoning. It gives fraud analysts a clear explanation for why a transaction was blocked, verified, or escalated.

## Production Upgrade Path

Future production enhancements include:

- Vertex AI Vector Search
- Vertex AI RAG Engine
- Gemini Enterprise Agent Platform Agent Builder
- Agent Gateway / MCP tool layer
- Human-in-the-loop analyst workflow
- Explanation quality evaluation
- Grounding and citation validation

## Next Step

Week 9 will focus on introducing the first multi-agent workflow with Retrieval Agent, Analysis Agent, Governance Agent, and Decision Agent.