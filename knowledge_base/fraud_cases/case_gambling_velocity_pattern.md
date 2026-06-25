# Fraud Case Pattern: Gambling Merchant Velocity Risk

## Document ID
case_gambling_velocity_pattern

## Scenario
A customer performs suspicious activity involving gambling merchants with increased transaction frequency.

## Common Signals
- Merchant category: GAMBLING
- Multiple transactions in a short period
- Risky country indicator
- High or medium fraud probability
- Unusual customer behavior compared with recent baseline

## Investigation Guidance
Review:

- 1-hour transaction count
- 24-hour transaction count
- Merchant repetition
- Customer average transaction amount
- Device behavior
- Previous gambling-related disputes or chargebacks

## Recommended Decision
- VERIFY when model probability is between 0.60 and 0.85
- BLOCK when model probability is above 0.85 and other risk signals align
- HUMAN_REVIEW when evidence is mixed