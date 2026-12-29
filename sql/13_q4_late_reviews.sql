-- Question: Q4. Are late deliveries associated with worse reviews?
-- Tables:   clean_orders, clean_reviews
-- Grain:    one row per delivery-delay group
-- Metrics:  Average review score, Bad-review share, Days late
-- Result:   Orders 8+ days late average 1.70 stars vs 4.29 for on-time orders, and 79.3% get a bad
--           review vs 9.2% (+70.1 points). Even 1-7 days late: 49.4%. Association, not proof of cause.

CREATE OR REPLACE TABLE result_q4 AS
WITH reviewed AS (
  SELECT
    o.order_id,
    r.review_score,
    CASE
      WHEN o.days_late <= 0 THEN '1. on time or early'
      WHEN o.days_late <= 7 THEN '2. 1-7 days late'
      ELSE '3. 8+ days late'
    END AS delay_group
  FROM clean_orders o
  JOIN clean_reviews r ON o.order_id = r.order_id
  WHERE o.days_late IS NOT NULL
)
SELECT
  delay_group,
  COUNT(*) AS orders,
  AVG(review_score) AS avg_review,
  COUNT(*) FILTER (WHERE review_score <= 2) / COUNT(*) AS bad_review_share
FROM reviewed
GROUP BY delay_group
ORDER BY delay_group;


-- Average score per exact number of days late, for charting
CREATE OR REPLACE TABLE result_q4_by_day AS
SELECT
  o.days_late,
  COUNT(*) AS orders,
  AVG(r.review_score) AS avg_review
FROM clean_orders o
JOIN clean_reviews r ON o.order_id = r.order_id
WHERE o.days_late BETWEEN -20 AND 30
GROUP BY o.days_late
ORDER BY o.days_late;