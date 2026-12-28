-- Purpose: apply the data decisions once, for all later queries

-- One row per delivered order inside the date window (D1, D2)
CREATE OR REPLACE VIEW clean_orders AS
SELECT
  o.order_id,
  c.customer_unique_id,
  c.customer_state,
  o.order_purchase_timestamp,
  CAST(o.order_purchase_timestamp AS DATE) AS purchase_date,
  date_trunc('month', o.order_purchase_timestamp) AS purchase_month,
  CAST(o.order_estimated_delivery_date AS DATE) AS estimated_date,
  CAST(o.order_delivered_customer_date AS DATE) AS delivered_date,
  date_diff('day', estimated_date, delivered_date) AS days_late,
  days_late > 0 AS is_late
FROM raw_orders o
JOIN raw_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- One row per item of the orders in clean_orders (D6)
CREATE OR REPLACE VIEW clean_items AS
SELECT
  i.order_id,
  i.order_item_id,
  i.product_id,
  i.price,
  i.freight_value,
  COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_en
FROM raw_items i
JOIN clean_orders o ON i.order_id = o.order_id
LEFT JOIN raw_products p ON i.product_id = p.product_id
LEFT JOIN raw_translation t ON p.product_category_name = t.product_category_name;

-- One row per reviewed order: the latest review only (D5)
CREATE OR REPLACE VIEW clean_reviews AS
SELECT
  r.order_id,
  r.review_score,
  r.review_answer_timestamp
FROM raw_reviews r
JOIN clean_orders o ON r.order_id = o.order_id
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY r.order_id
  ORDER BY r.review_answer_timestamp DESC, r.review_id
) = 1;