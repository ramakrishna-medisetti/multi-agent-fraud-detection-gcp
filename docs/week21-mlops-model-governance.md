# Week 21: MLOps and Model Governance Foundation

## Objective

Week 21 adds MLOps and model governance foundations for the fraud prediction model.

The fraud model was already trained using BigQuery ML. This week makes the model auditable and governable by adding a model registry, evaluation history, governance checks, and current-model tracking.

## Workflow

```text
BigQuery ML fraud model
→ Model evaluation
→ Model registry entry
→ Evaluation history record
→ Governance threshold check
→ Current active model tracking