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
