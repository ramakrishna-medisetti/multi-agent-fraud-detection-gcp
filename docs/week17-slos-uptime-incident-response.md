# Week 17: SLOs, Uptime Checks, Notification Channels, and Incident Response

## Objective

Add service reliability and operations readiness for the Agentic Fraud Decision API.

Week 17 extends the monitoring foundation by adding an API Gateway uptime check, Pub/Sub notification channel, uptime alert policy, SLO targets, and incident response runbook.

## Final Reliability Architecture

```text
API Gateway
→ Uptime check
→ Uptime alert policy
→ Pub/Sub notification channel
→ Incident response runbook