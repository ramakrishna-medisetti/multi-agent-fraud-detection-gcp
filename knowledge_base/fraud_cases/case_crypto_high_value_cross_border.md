# Fraud Case Pattern: High-Value Crypto Cross-Border Transaction

## Document ID
case_crypto_high_value_cross_border

## Scenario
A customer initiates a high-value crypto-related transaction from a card-not-present channel involving a high-risk country.

## Common Signals
- Merchant category: CRYPTO
- Amount significantly higher than normal
- Country classified as high risk
- Channel: ECOM or MOBILE
- Fraud probability above 0.85
- Composite rule risk score above 0.75

## Investigation Guidance
Investigators should review:

- Customer transaction history
- Device history
- Merchant legitimacy
- Prior fraud cases involving the same merchant
- Cross-border activity pattern
- Whether the customer has previously used crypto merchants

## Recommended Decision
When model probability is high and policy indicators align:

- Recommended action: BLOCK
- Escalation: Fraud operations review
- Evidence: High amount, crypto merchant, risky geography, model confidence