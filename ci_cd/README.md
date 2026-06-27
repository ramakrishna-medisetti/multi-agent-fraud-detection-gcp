# Week 15 CI/CD Automation

## Objective

Add automated validation and deployment support for the Agentic Fraud Decision Platform.

The CI/CD flow validates Python code, verifies security controls, builds the Cloud Run image, deploys the service, and confirms direct Cloud Run access remains blocked.

## Files

```text
ci_cd/
├── run_validation.sh
├── cloudbuild-deploy.yaml
└── README.md