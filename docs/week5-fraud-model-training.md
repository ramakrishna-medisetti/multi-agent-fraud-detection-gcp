# Week 5: Fraud Prediction Model Training

## Objective

Train a baseline fraud prediction model using BigQuery ML on engineered transaction features.

## Flow

fraud_ml.transaction_features
→ BigQuery ML Logistic Regression Model
→ Model Evaluation
→ Fraud Probability Scores
→ Recommended Actions
→ Semantic Fraud Prediction View

## Implemented Components

- BigQuery ML logistic regression model
- Model evaluation query
- Fraud prediction scoring table
- Semantic prediction view
- Model weights inspection
- Validation SQL queries

## Model Type

Baseline model:

- BigQuery ML Logistic Regression

## Features Used

- amount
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
- customer_risky_country_seen_24hr
- customer_merchant_txn_count
- customer_device_txn_count

## Target Label

- synthetic_fraud_label

## Output

- predicted_fraud_label
- fraud_probability
- recommended_action

## Important Note

This is a baseline model trained on synthetic labels generated from rule-based risk scoring. In production, this model would be trained on confirmed fraud outcomes, chargebacks, dispute labels, investigator decisions, and known fraud cases.

## Next Step

Week 6 will focus on the Knowledge Layer using AML policies, fraud cases, regulatory documents, RAG, and Vector Search.