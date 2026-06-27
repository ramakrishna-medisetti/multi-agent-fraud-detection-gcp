# Week 15: CI/CD Pipeline and Automated Validation

## Objective

Add CI/CD automation for the Agentic Fraud Decision Platform.

The goal is to validate the application, deploy the Cloud Run service, and confirm that core security controls remain intact after deployment.

## Final CI/CD Flow

```text
Developer change
→ Local validation
→ Cloud Build pipeline
→ Docker build
→ Artifact Registry push
→ Cloud Run deployment
→ Post-deploy security check
→ API Gateway validation
→ BigQuery audit validation