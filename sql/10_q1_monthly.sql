-- Question: Q1. How did revenue and orders develop month by month?
-- Tables:   clean_orders, clean_items
-- Grain:    one row per purchase month
-- Metrics:  Orders, Revenue, Average order value (AOV)
-- Result:   Revenue grew strongly in 2017, then levelled off at R$ 826k-978k per month in 2018.
--           Growth came from more orders, not a higher AOV (R$ 124-149). Peak: Nov 2017.

CREATE OR REPLACE TABLE result_q1 AS
SELECT
  o.purchase_month,
  COUNT(DISTINCT o.order_id) AS orders,
  SUM(i.price) AS revenue,
  SUM(i.price) / COUNT(DISTINCT o.order_id) AS aov
FROM clean_orders o
JOIN clean_items i ON o.order_id = i.order_id
GROUP BY o.purchase_month
ORDER BY o.purchase_month;

