-- Question: Q2. Which product categories bring the most revenue?
-- Tables:   clean_items
-- Grain:    one row per category
-- Metrics:  Revenue, Orders
-- Result:   health_beauty leads (R$ 1.23M, 9.3%). No category dominates, but 8 of 74 bring
--           half the revenue and the top 10 bring 62.5%.

CREATE OR REPLACE TABLE result_q2 AS
WITH per_category AS (
  SELECT
    category_en,
    SUM(price) AS revenue,
    COUNT(*) AS items,
    COUNT(DISTINCT order_id) AS orders
  FROM clean_items
  GROUP BY category_en
)
SELECT
  category_en,
  revenue,
  items,
  orders,
  revenue / SUM(revenue) OVER () AS revenue_share,
  SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () AS cumulative_share
FROM per_category
ORDER BY revenue DESC;