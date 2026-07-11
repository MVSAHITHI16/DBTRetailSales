-- Compiles to plain SQL you can paste straight into a Databricks SQL /
-- Power BI / Tableau dashboard tile. dbt won't materialize this as a
-- table — it's just version-controlled, ref-aware scratch SQL.
-- Tile: "Top 10 customers by revenue, last 6 months"

select
    customer_name,
    revenue_last_6_months,
    products_purchased,
    revenue_rank
from {{ ref('customer_revenue_summary') }}
order by revenue_rank
limit 10
