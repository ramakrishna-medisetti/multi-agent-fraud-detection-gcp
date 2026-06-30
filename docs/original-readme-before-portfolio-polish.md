# Multi-Agentic Fraud Detection Platform on Google Cloud

This repository contains a production-style, cost-optimized prototype of an enterprise-grade Multi-Agentic Fraud Detection and Decision Intelligence Platform on Google Cloud.

## Business Objective
Detect, explain, and act on suspicious banking transactions in real time while maintaining complete explainability, governance, auditability, and human oversight.

## Target Architecture Flow
Transaction Systems → Pub/Sub Ingestion → Dataflow Streaming Engine → BigQuery Warehouse Layers → Predictive AI/ML Layer → RAG Policy Grounding → Multi-Agent Orchestration (Gemini Agent Platform) → Cloud Run Action Gateways → Unified Logging & Evaluation

## Week 1 Baseline Infrastructure (Deployed)
- **State Management:** Secure, version-controlled remote backend utilizing Google Cloud Storage.
- **Ingestion Grid:** Resilient Pub/Sub event streams configured with a dedicated Dead-Letter Queue (DLQ) topology.
- **Data Warehouse:** Multi-tiered BigQuery datasets segmenting raw events, curated profiles, engineered machine learning features, and security audit logs.
- **Container Registry:** Regional Artifact Registry setup prepared to host upcoming streaming applications and MCP gateways.

All core infrastructure is defined and maintained strictly via Infrastructure as Code (Terraform) to guarantee repeatable deployments.
