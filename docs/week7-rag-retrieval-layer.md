# Week 7: RAG Retrieval Layer

## Objective

Build the first retrieval layer that connects fraud predictions with AML policies, fraud case patterns, and governance knowledge.

## Architecture Flow

Fraud Prediction
→ Retrieval Query
→ Knowledge Base Chunks
→ Local Retrieval Index
→ Retrieved Policy Context
→ Policy-Grounded Fraud Explanation

## Implemented Components

- Local knowledge ingestion script
- Markdown chunking logic
- TF-IDF based local retrieval index
- Policy context retrieval script
- High-risk transaction extraction query
- Policy-grounded fraud explanation generator

## Input Sources

- AML policies
- Fraud case patterns
- Fraud risk review guidelines
- Fraud prediction output from Week 5

## Output

- Retrieved policy context
- Ranked document evidence
- Policy-grounded fraud explanation
- Recommended action support

## Business Value

This layer improves explainability by connecting model predictions to policy and case evidence. It helps fraud analysts understand why a transaction was flagged and provides a foundation for future agentic workflows.

## Current Implementation

This week uses a lightweight local retrieval baseline. It is suitable for local development and interview demonstration.

## Production Upgrade Path

A production version should use:

- Vertex AI Embeddings
- Vertex AI Vector Search
- Vertex AI RAG Engine
- Gemini for natural language explanation
- Prompt grounding and citation validation
- Audit logging of retrieved evidence

## Next Step

Week 8 will upgrade this retrieval foundation into a Gemini-powered Fraud Explanation Agent.