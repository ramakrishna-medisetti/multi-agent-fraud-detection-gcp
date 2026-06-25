# Week 6: Knowledge Layer and RAG Foundation

## Objective

Build the foundational knowledge layer for fraud investigation, AML policy grounding, and future RAG-based agent explanations.

## Flow

Markdown Knowledge Documents
→ Google Cloud Storage
→ BigQuery Knowledge Metadata
→ Searchable Knowledge Registry
→ Ready for RAG / Vector Search / Gemini Grounding

## Implemented Components

- AML policy documents
- Fraud case pattern documents
- Regulatory review guideline document
- GCS knowledge document upload
- BigQuery knowledge metadata table
- Metadata registration SQL
- Validation queries

## Knowledge Categories

- AML policies
- Fraud case patterns
- Regulatory and governance guidelines

## Documents Created

- aml_policy_high_risk_countries.md
- aml_policy_crypto_transactions.md
- aml_policy_structuring.md
- case_crypto_high_value_cross_border.md
- case_gambling_velocity_pattern.md
- case_card_not_present_device_risk.md
- fraud_risk_review_guidelines.md

## Metadata Captured

- document_id
- document_type
- title
- domain
- risk_category
- gcs_uri
- version
- effective_date
- owner
- tags
- created_at
- updated_at

## Business Value

This layer gives future AI agents policy-grounded and case-grounded knowledge for explaining fraud decisions. It connects fraud model predictions with AML rules, known fraud patterns, and audit-friendly decision guidance.

## Next Step

Week 7 will focus on the RAG retrieval layer using embeddings, vector search, and Gemini-grounded fraud explanations.