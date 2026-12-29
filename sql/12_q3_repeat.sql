-- Question: Q3. What share of customers buy more than once?
-- Tables:   clean_orders
-- Grain:    one row in total
-- Metrics:  Repeat-customer rate
-- Result:   Only 3.0% of customers (2,789 of 93,104) bought more than once. Sales depend on new
--           customers. Late first-time buyers had little time to return, so this is a low estimate.

CREATE OR REPLACE TABLE result_q3 AS
WITH per_customer AS (
  SELECT
    customer_unique_id,
    COUNT(*) AS n_orders
  FROM clean_orders
  GROUP BY customer_unique_id
)
SELECT
  COUNT(*) AS customers,
  COUNT(*) FILTER (WHERE n_orders >= 2) AS repeat_customers,
  COUNT(*) FILTER (WHERE n_orders >= 2) / COUNT(*) AS repeat_rate
FROM per_customer;