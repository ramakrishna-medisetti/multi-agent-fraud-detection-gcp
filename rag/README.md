# Week 7: Local RAG Retrieval Layer

## Objective

Build a lightweight local retrieval layer over AML policies, fraud case patterns, and governance documents.

## Flow

knowledge_base/*.md
→ document chunking
→ local retrieval index
→ top-k policy retrieval
→ policy-grounded fraud explanation

## Components

- ingest_knowledge_base.py
- retrieve_policy_context.py
- generate_fraud_explanation.py
- local vector store folder

## Commands

Create local index:

```bash
python rag/ingest_knowledge_base.py