# Week 4: Curated Layer and Feature Engineering Foundation

## Objective

Transform raw transaction events into curated, analytics-ready, and model-ready fraud detection features.

## Flow

fraud_raw.transactions_raw
→ fraud_curated.transactions_enriched
→ fraud_ml.transaction_features
→ fraud_semantic risk views

## Implemented Components

- Curated transaction table
- Rule-based risk flags
- Risk scoring features
- Customer-level behavioral features
- Transaction risk signal view
- Customer risk profile view
- Validation SQL queries

## Key Features

- high_amount_flag
- risky_country_flag
- risky_merchant_category_flag
- card_not_present_flag
- high_risk_pattern_flag
- amount_risk_score
- geo_risk_score
- merchant_risk_score
- composite_rule_risk_score
- customer_txn_count_1hr
- customer_txn_count_24hr
- customer_avg_amount_24hr
- synthetic_fraud_label

## Business Value

This layer converts raw event data into trusted fraud risk signals that can be used for predictive model training, semantic analytics, RAG grounding, and downstream multi-agent decisioning.

## Next Step

Week 5 will focus on fraud prediction model training using the fraud_ml.transaction_features table.