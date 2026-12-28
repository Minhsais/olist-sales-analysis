-- Q1: orders per status
SELECT order_status, COUNT(*) AS n
FROM raw_orders
GROUP BY order_status
ORDER BY n DESC;
-- result:
-- order_status	n
-- delivered	96478
-- shipped	1107
-- canceled	625
-- unavailable	609
-- invoiced	314
-- processing	301
-- created	5
-- approved	2

-- Q2: orders per purchase month
SELECT
  date_trunc('month', order_purchase_timestamp) AS month,
  COUNT(*) AS n
FROM raw_orders
GROUP BY month
ORDER BY month;
-- result:
/* 
month	n
2016-09-01 00:00:00	4
2016-10-01 00:00:00	324
2016-12-01 00:00:00	1
2017-01-01 00:00:00	800
2017-02-01 00:00:00	1780
2017-03-01 00:00:00	2682
2017-04-01 00:00:00	2404
2017-05-01 00:00:00	3700
2017-06-01 00:00:00	3245
2017-07-01 00:00:00	4026
2017-08-01 00:00:00	4331
2017-09-01 00:00:00	4285
2017-10-01 00:00:00	4631
2017-11-01 00:00:00	7544
2017-12-01 00:00:00	5673
2018-01-01 00:00:00	7269
2018-02-01 00:00:00	6728
2018-03-01 00:00:00	7211
2018-04-01 00:00:00	6939
2018-05-01 00:00:00	6873
2018-06-01 00:00:00	6167
2018-07-01 00:00:00	6292
2018-08-01 00:00:00	6512
2018-09-01 00:00:00	16
2018-10-01 00:00:00	4
*/ 

-- Q3: delivered orders with no delivery date
SELECT COUNT(*) AS n
FROM raw_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;
-- result:
/* 
n
8
*/

-- Q4: orders delivered before they were purchased
SELECT COUNT(*) AS n
FROM raw_orders
WHERE order_delivered_customer_date < order_purchase_timestamp;
-- result: n 0

-- Q5: customer_id vs customer_unique_id
SELECT
  COUNT(DISTINCT customer_id) AS customer_ids,
  COUNT(DISTINCT customer_unique_id) AS real_customers
FROM raw_customers;
-- result: customer_ids = 99441, real_customers = 96096

-- Q6: orders with more than one review
WITH multi AS (
  SELECT
    order_id,
    COUNT(*) AS n_reviews,
    COUNT(DISTINCT review_answer_timestamp) AS n_times
  FROM raw_reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
)
SELECT
  COUNT(*) AS orders_with_several_reviews,
  COUNT(*) FILTER (WHERE n_times < n_reviews) AS orders_with_same_time
FROM multi;
-- result: orders_with_several_reviews	orders_with_same_time
-- 547	0

-- Q7: delivered orders per customer state, inside the date window
SELECT
  c.customer_state,
  COUNT(*) AS n
FROM raw_orders o
JOIN raw_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY c.customer_state
ORDER BY n DESC;
-- result:
/*
customer_state	n
SP	40406
RJ	12310
MG	11319
RS	5328
PR	4903
SC	3537
BA	3253
DF	2074
ES	1992
GO	1950
PE	1587
CE	1273
PA	942
MT	885
MA	713
MS	701
PB	516
PI	475
RN	470
AL	396
SE	332
TO	274
RO	243
AM	145
AC	80
AP	67
RR	40

*/


-- Orphan checks: rows with no match in the other table
SELECT 'items -> orders' AS check_name, COUNT(*) AS orphans
FROM raw_items i LEFT JOIN raw_orders o ON i.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'items -> products', COUNT(*)
FROM raw_items i LEFT JOIN raw_products p ON i.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'orders -> customers', COUNT(*)
FROM raw_orders o LEFT JOIN raw_customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'reviews -> orders', COUNT(*)
FROM raw_reviews r LEFT JOIN raw_orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;
-- result: all 0

-- Q8a: products with no category
SELECT COUNT(*) AS n
FROM raw_products
WHERE product_category_name IS NULL;
-- result: n = 610

-- Q8b: categories with no English translation
SELECT p.product_category_name, COUNT(*) AS n_products
FROM raw_products p
LEFT JOIN raw_translation t
  ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL
GROUP BY p.product_category_name;
-- result:
/*

product_category_name	n_products
pc_gamer	3
portateis_cozinha_e_preparadores_de_alimentos	10

*/
-- Q9: translation column names
DESCRIBE raw_translation;
-- result: product_category_name, product_category_name_english
/*
column_name	column_type	null	key	default	extra
product_category_name	VARCHAR	YES			
product_category_name_english	VARCHAR	YES			

*/