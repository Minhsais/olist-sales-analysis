# Olist Sales Analysis

Sales analysis of the Olist Brazilian e-commerce dataset, using SQL (DuckDB), Python and Power BI.

## Business questions

Headline question: Q4, because it links operations (delivery) to customer experience (reviews) and can be tested statistically.

**Q1. How did revenue and orders develop month by month?**
- Who cares: head of sales, finance team
- Decision it supports: how to set monthly sales targets and when to schedule marketing campaigns
- Answered by: revenue, orders and average order value (AOV), per purchase month

**Q2. Which product categories bring the most revenue?**
- Who cares: category managers, seller acquisition team
- Decision it supports: which categories to promote and where to recruit more sellers
- Answered by: revenue and orders, per product category

**Q3. What share of customers buy more than once?**
- Who cares: CRM / marketing team
- Decision it supports: whether to spend budget on keeping existing customers or on finding new ones
- Answered by: repeat-customer rate

**Q4 (headline). Are late deliveries associated with worse reviews?**
- Who cares: logistics team, seller relations
- Decision it supports: whether to invest in faster delivery or more realistic delivery estimates
- Answered by: average review score and bad-review share, per delivery-delay group (based on days late)

**Q5. Which states have the most late deliveries?**
- Who cares: logistics team, regional carrier managers
- Decision it supports: in which states to renegotiate with carriers or adjust delivery estimates first
- Answered by: late share, shown with orders, per customer state

## Data

- Dataset: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)
- License: CC BY-NC-SA 4.0
- Downloaded on 26 Dec 2026

The data files are not included in this repository.

## Data decisions

**D1. Order statuses: only `delivered` orders count.** They are 96,478 of 99,441 orders (97.0%; profile query 1). The other orders were cancelled or not yet completed, so they have no confirmed delivery or final sale.

**D2. Date window: purchases from 2017-01 to 2018-08.** This keeps 99,092 of 99,441 orders (99.6%; profile query 2). The months before it have at most 324 orders and November 2016 has none, while September and October 2018 have only 16 and 4. Including them would make the trend look like a sudden start and a collapse.

**D3. Missing delivery dates.** 8 delivered orders have no delivery date (profile query 3). They stay in Revenue and Orders, because the sale happened, but are left out of Days late and Late share, because lateness can't be calculated.

**D4. Impossible dates: none found.** No order was delivered before it was purchased (profile query 4), so no orders are removed for this reason.

**D5. One review per order: the latest one.** 547 orders have more than one review (profile query 6). Only the review with the latest answer timestamp is used, so no order counts twice and the score reflects the customer's final opinion. No order has two reviews with the same timestamp, so the latest one is always clear.

**D6. Category labels.** Categories are shown in English. 2 categories (13 products) have no translation and keep their Portuguese name. 610 of 32,951 products (1.9%) have no category and are labelled `unknown` (profile query 8). None of them are removed, so total revenue stays complete.

**D7. Minimum 100 orders per state for Q5.** AC (80), AP (67) and RR (40) are left out of the state ranking (187 of 96,211 orders, 0.2%; profile query 7), because a few late orders would change their late share a lot. They still count in all other metrics.

**D8. A customer is one `customer_unique_id`.** `customer_id` is new for every order (99,441 IDs for 99,441 orders), so it would give a repeat rate of 0%. `customer_unique_id` identifies 96,096 actual people (profile query 5).
_To be added: order statuses, date window and cleaning rules._

## Metric definitions

The date window applies to the purchase date. Exact dates and order statuses are listed in Data decisions.

| Metric | Definition | Grain | Filters |
|---|---|---|---|
| Days late | Actual delivery date minus estimated delivery date, in whole calendar days; negative = early, 0 = on time, above 0 = late | order | delivered; delivery date not missing; inside date window |
| Late share | Orders with days late above 0, divided by all orders that pass the filters | order | same as Days late |
| Revenue | Sum of item price, excluding freight | order item, summed | delivered; inside date window |
| Orders | Number of distinct order IDs | order | delivered; inside date window |
| Average order value (AOV) | Revenue divided by orders | order | same as Revenue and Orders |
| Repeat-customer rate | Customers with 2 or more orders, divided by customers with at least 1 order; a customer is one `customer_unique_id` | customer | delivered; inside date window |
| Average review score | Mean review score (1–5); if an order has several reviews, only the latest one is used | order | delivered; has a review; inside date window |
| Bad-review share | Orders with a review score of 1 or 2, divided by all reviewed orders; latest review only | order | same as Average review score |

## Method

_To be added._

## Findings

_To be added._

## Recommendations

_To be added._

## Dashboard

_To be added._

## Limitations

_To be added._

## How to run

_To be added._

## Repo structure

_To be added._