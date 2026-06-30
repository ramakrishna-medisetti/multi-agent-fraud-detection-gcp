# Architecture Review Guide

## End-to-End Architecture

Transaction events are generated and published to Pub/Sub. Dataflow streams the events into BigQuery raw tables. Curated and ML feature layers prepare fraud signals. BigQuery ML scores fraud risk. A semantic layer exposes governed prediction views. RAG retrieval grounds fraud explanations using AML policy and case documents. Gemini generates explainable fraud narratives. Multi-agent orchestration performs retrieval, analysis, governance review, and final decisioning. Cloud Run exposes the fraud decision API behind API Gateway. Action and case workflows simulate fraud operations. MLOps scripts register models, validate governance, check drift, and assess retraining readiness. Agent evaluation validates responsible AI controls. Executive views expose readiness and governance KPIs.

## Key Design Decisions

- BigQuery is used as the analytical, ML, semantic, and audit backbone.
- Cloud Run hosts the decision API for scalable stateless serving.
- API Gateway separates public front-door access from private backend execution.
- Secret Manager protects API authentication material.
- RAG and Gemini are used for explainability, not uncontrolled autonomous execution.
- Human review is added for high-risk fraud actions.
- MLOps governance and drift checks make model lifecycle management explicit.
- Agent safety controls validate grounding, traceability, action boundaries, and auditability.
