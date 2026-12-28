
CREATE OR REPLACE TABLE raw_orders AS
SELECT * FROM read_csv('data/raw/olist_orders_dataset.csv');

CREATE OR REPLACE TABLE raw_items AS
SELECT * FROM read_csv('data/raw/olist_order_items_dataset.csv');

CREATE OR REPLACE TABLE raw_customers AS
SELECT * FROM read_csv('data/raw/olist_customers_dataset.csv');

CREATE OR REPLACE TABLE raw_reviews AS
SELECT * FROM read_csv('data/raw/olist_order_reviews_dataset.csv');

CREATE OR REPLACE TABLE raw_products AS
SELECT * FROM read_csv('data/raw/olist_products_dataset.csv');

CREATE OR REPLACE TABLE raw_translation AS
SELECT * FROM read_csv('data/raw/product_category_name_translation.csv');