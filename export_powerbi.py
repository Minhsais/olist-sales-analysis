# export_powerbi.py: saves the clean data as one Excel file for Power BI
from pathlib import Path
import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "dashboard" / "olist_powerbi.xlsx"
OUT.parent.mkdir(exist_ok=True)

QUERIES = {
    # one row per order
    "orders": """
        SELECT
          DENSE_RANK() OVER (ORDER BY o.order_id) AS order_no,
          DENSE_RANK() OVER (ORDER BY o.customer_unique_id) AS customer_no,
          o.purchase_date,
          o.customer_state,
          o.days_late,
          CAST(o.is_late AS INTEGER) AS is_late,
          CASE
            WHEN o.days_late IS NULL THEN NULL
            WHEN o.days_late <= 0 THEN '1. on time or early'
            WHEN o.days_late <= 7 THEN '2. 1-7 days late'
            ELSE '3. 8+ days late'
          END AS delay_group,
          r.review_score
        FROM clean_orders o
        LEFT JOIN clean_reviews r ON o.order_id = r.order_id
        ORDER BY order_no
    """,
    # one row per item; order_no is the same number as in orders
    "items": """
        WITH numbered AS (
          SELECT order_id, DENSE_RANK() OVER (ORDER BY order_id) AS order_no
          FROM clean_orders
        )
        SELECT n.order_no, i.category_en AS category, i.price
        FROM clean_items i
        JOIN numbered n ON i.order_id = n.order_id
        ORDER BY n.order_no, i.order_item_id
    """,
    # one row per day in the date window
    "dates": """
        SELECT
          CAST(d AS DATE) AS date,
          YEAR(d) AS year,
          strftime(d, '%Y-%m') AS month
        FROM range(TIMESTAMP '2017-01-01', TIMESTAMP '2018-09-01', INTERVAL 1 DAY) AS t(d)
    """,
}

con = duckdb.connect(str(ROOT / "olist.duckdb"), read_only=True)
with pd.ExcelWriter(OUT, engine="xlsxwriter", datetime_format="yyyy-mm-dd") as writer:
    for name, query in QUERIES.items():
        df = con.execute(query).df()
        df.to_excel(writer, sheet_name=name, index=False)
        # turn each sheet into a formatted Excel table, so Power BI can read it
        writer.sheets[name].add_table(
            0, 0, len(df), len(df.columns) - 1,
            {"name": name, "columns": [{"header": c} for c in df.columns]},
        )
        print(f"{name}: {len(df)} rows")
con.close()
print(f"Saved {OUT}")