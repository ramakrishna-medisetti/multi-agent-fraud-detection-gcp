# AML Policy: Crypto Transaction Risk

## Document ID
aml_crypto_transactions

## Purpose
This policy defines monitoring rules for cryptocurrency-related merchant activity.

## Risk Indicators

Crypto transactions may require additional scrutiny when they show:

- High transaction amount
- Cross-border payment behavior
- High-risk country involvement
- Card-not-present channel
- Velocity pattern across multiple transactions
- Use of new device or unrecognized merchant

## Enhanced Review Criteria

A crypto transaction should be escalated when:

- Transaction amount is significantly above customer history
- Transaction originates from or routes through a high-risk jurisdiction
- Device, merchant, or channel risk is elevated
- Model fraud probability is high

## Recommended Action

- BLOCK for very high fraud probability and high-risk jurisdiction combination
- VERIFY when transaction is suspicious but not conclusive
- HUMAN_REVIEW when policy evidence is mixed
- ALLOW when risk is low and behavior is consistent

## Agent Usage

The Fraud Explanation Agent should cite this document when explaining crypto-related risk decisions.