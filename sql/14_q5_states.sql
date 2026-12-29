-- Question: Q5. Which states have the most late deliveries?
-- Tables:   clean_orders
-- Grain:    one row per customer state with at least 100 orders (D7)
-- Metrics:  Late share, Orders, Days late
-- Result:   Late share is highest in the Northeast (AL 21.5%, MA 17.5%, SE 15.4%). RJ is the best
--           first target: 12.1% late, nearly twice the average, and 1,495 late orders.

CREATE OR REPLACE TABLE result_q5 AS
SELECT
  customer_state,
  COUNT(*) AS orders,
  COUNT(*) FILTER (WHERE is_late) AS late_orders,
  COUNT(*) FILTER (WHERE is_late) / COUNT(*) AS late_share,
  AVG(days_late) FILTER (WHERE is_late) AS avg_days_when_late
FROM clean_orders
WHERE days_late IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY late_share DESC;