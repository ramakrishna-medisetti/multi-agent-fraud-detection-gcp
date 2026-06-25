# AML Policy: High-Risk Countries

## Document ID
aml_high_risk_countries

## Purpose
This policy defines risk indicators for transactions involving high-risk jurisdictions.

## Policy Rules
Transactions involving high-risk countries require enhanced monitoring when combined with one or more of the following:

- High transaction amount
- Card-not-present channel
- Crypto, gambling, or high-value electronics merchant category
- New device or unusual device behavior
- Cross-border transaction pattern
- Repeated activity within a short time window

## High-Risk Country Examples
For this proof of concept, the following synthetic country codes are treated as elevated risk indicators:

- IR
- RU
- NG
- KP

## Recommended Action
If a transaction involves a high-risk country and has high fraud probability:

- Fraud probability >= 0.85: BLOCK
- Fraud probability >= 0.60: VERIFY
- Fraud probability >= 0.40: HUMAN_REVIEW
- Fraud probability < 0.40: ALLOW

## Agent Usage
The Retrieval Agent should use this document when explaining why a transaction involving a high-risk country was flagged.