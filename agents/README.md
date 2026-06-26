# Agents

This folder contains agent-oriented components for the multi-agent fraud detection platform.

## Week 8 Agent

### Gemini Fraud Explanation Agent

The first agent generates policy-grounded fraud explanations using:

- Fraud prediction output
- Local RAG retrieval context
- Gemini model generation
- BigQuery audit logging

## Default Model

- Model: gemini-2.5-flash
- Location: global

## Run

```bash
source rag/.venv/bin/activate

export PROJECT_ID="agentic-fraud-poc-1782221815"
export REGION="global"
export GEMINI_MODEL="gemini-2.5-flash"

python agents/fraud_explanation_agent.py