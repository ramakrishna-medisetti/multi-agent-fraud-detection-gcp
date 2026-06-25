# Fraud Case Pattern: Card-Not-Present Device Risk

## Document ID
case_card_not_present_device_risk

## Scenario
A card-not-present transaction is initiated from a device or channel that increases fraud risk.

## Common Signals
- Channel: ECOM or MOBILE
- New or unusual device
- High-value merchant category
- High-risk geography
- High model fraud probability
- Previous suspicious transaction pattern

## Investigation Guidance
Review:

- Device ID history
- Customer device count
- Merchant category
- Amount compared with customer average
- Whether customer has used similar channel before

## Recommended Decision
- VERIFY if device and channel risk are elevated
- BLOCK if device risk combines with high fraud probability and high-risk geography
- ALLOW if device behavior is consistent and model probability is low