# AML Policy: Structuring and Velocity Monitoring

## Document ID
aml_structuring_velocity

## Purpose
This policy defines indicators of structuring, transaction splitting, and abnormal velocity.

## Risk Indicators
Structuring or velocity risk may exist when:

- A customer performs multiple transactions within a short window
- Transaction amounts are repeatedly close to review thresholds
- Multiple merchants are used in a short time
- Same device is used across suspicious transactions
- Multiple devices are used by the same customer unusually
- Transaction pattern changes suddenly

## Monitoring Windows
The fraud platform should monitor:

- Customer transaction count within 1 hour
- Customer transaction count within 24 hours
- Customer average amount over 24 hours
- Merchant and device usage patterns

## Recommended Action
- VERIFY for moderate velocity risk
- HUMAN_REVIEW for unclear but suspicious patterns
- BLOCK when velocity risk combines with high-risk merchant, high amount, and high fraud probability

## Agent Usage
The Analysis Agent should use this document to explain customer behavior anomalies.