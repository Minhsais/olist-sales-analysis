# Olist Sales Analysis

Sales analysis of the Olist Brazilian e-commerce dataset, using SQL (DuckDB), Python and Power BI.

**Key finding:** 62% of late orders get a bad review, compared with 9% of on-time orders. Scores fall fastest in the first week of delay.

![Dashboard page on late deliveries and customer reviews](dashboard/page2_delivery.png)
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

1. Load the CSV files into DuckDB without changes (`sql/01_load.sql`).
2. Profile the data and write down each data decision (`sql/checks/01_profile.sql`).
3. Build clean views that apply those decisions once (`sql/02_clean.sql`).
4. Answer each question in its own SQL file and check the totals against each other.
5. Test the headline finding with a Mann-Whitney test, a bootstrap confidence interval and two robustness checks.

## Findings

**1. Late orders get much worse reviews (headline).** 62.4% of late orders get a bad review (1-2 stars), compared with 9.2% of on-time orders: a gap of 53.2 percentage points (95% CI: 52.0 to 54.3). Orders 8+ days late average 1.70 stars, against 4.29 for on-time orders. Late orders are only 6.7% of reviewed orders but receive about a third of all bad reviews. The score falls fastest in the first week: from 4.03 on the promised day to 2.68 at 3 days late and 1.81 at 6 days late, then it levels off. ([SQL](sql/13_q4_late_reviews.sql), [stats test](analysis/stats_test.ipynb))

**2. Rio de Janeiro is the best place to start improving delivery.** The highest late shares are in the Northeast (AL 21.5%, MA 17.5%, SE 15.4%), but those states have few orders. RJ combines a high late share (12.1%, against 6.8% overall) with 1,495 late orders. ([SQL](sql/14_q5_states.sql))

**3. Growth came from more orders, not bigger ones.** Monthly revenue rose from R$ 112k in January 2017 to a peak of R$ 988k in November 2017, then levelled off at R$ 826k-978k in 2018. Average order value stayed between R$ 124 and R$ 149. ([SQL](sql/10_q1_monthly.sql))

**4. Half the revenue comes from 8 of 74 categories.** health_beauty leads with R$ 1.23 million (9.3%), and the top 10 bring in 62.5%. ([SQL](sql/11_q2_categories.sql))

**5. Almost all customers buy only once.** Only 3.0% (2,789 of 93,104) ordered more than once, so sales depend on finding new customers. ([SQL](sql/12_q3_repeat.sql))

## Recommendations

1. **Prevent short delays first.** Scores fall fastest in the first week, so getting orders in on time should help more than shortening delays that are already long.
2. **Start in Rio de Janeiro.** It has both a high late share and many late orders. If its late share fell to the overall 6.8%, about 660 fewer orders would have been late.
3. **Test a second-purchase offer on a small group.** Only 3.0% of customers return, so measure whether an offer changes that before spending more.


## Dashboard

Built in Power BI (browser version) on a three-table model (`dates`, `orders`, `items`). The measures are written in DAX, and their totals match the SQL results.

**Delivery and reviews**

![Dashboard page on late deliveries and customer reviews](dashboard/page2_delivery.png)

**Sales overview**

![Dashboard page with revenue per month and top categories](dashboard/page1_sales.png)

## Limitations

- The link between late delivery and bad reviews is an association, not proof of cause. For example, a poor seller may both ship late and send worse products.
- 643 delivered orders (0.7%) have no review and are not part of the review analysis.
- Customers who first bought near August 2018 had little time to return, so the repeat-customer rate is probably a low estimate.
- The data covers 2017-01 to 2018-08 and may not describe the business today.

## How to run

1. Use Python 3.12 and run `pip install -r requirements.txt`.
2. Download the dataset from Kaggle and put the CSV files in `data/raw/`.
3. Run `python runall.py` to build `olist.duckdb`.
4. Open `analysis/stats_test.ipynb` and run all cells.
5. Optional: run `python export_powerbi.py` to create the Excel file used by the dashboard.

## Repo structure


```
runall.py              runs all SQL files in order
sql/                   load, clean and one file per question
sql/checks/            data profiling (run by hand)
analysis/              statistical test
requirements.txt       Python packages
export_powerbi.py      exports the clean data for Power BI
dashboard/             dashboard screenshots
```