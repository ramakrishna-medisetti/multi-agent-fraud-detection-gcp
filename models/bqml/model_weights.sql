SELECT
  *
FROM
  ML.WEIGHTS(
    MODEL `agentic-fraud-poc-1782221815.fraud_ml.fraud_logistic_regression_model`
  )
ORDER BY ABS(weight) DESC;