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