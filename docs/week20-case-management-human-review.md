# Week 20: Case Management and Human Review Workflow

## Objective

Week 20 introduces human-in-the-loop fraud case management.

The platform already created fraud decisions, action events, and operational fraud cases. This week adds analyst review, case status transitions, review audit records, and human review completion events.

## Workflow

```text
Fraud case created
→ Human analyst picks up case
→ Case moves to IN_REVIEW
→ Analyst records review outcome
→ Case moves to REVIEW_COMPLETED
→ Human review event is published
→ Review and status history are audited in BigQuery