-- One row per customer: their total revenue across ALL products over the
-- trailing window, plus a rank. This is the "who are my best customers"
-- table for the dashboard's top-N tile.

with base as (
    select * from {{ ref('customer_product_revenue') }}
),

agg as (
    select
        customer_id,
        customer_name,
        sum(monthly_revenue)          as revenue_last_6_months,
        count(distinct product_id)    as products_purchased,
        sum(monthly_orders)           as total_orders,
        min(revenue_month)            as first_active_month,
        max(revenue_month)            as last_active_month
    from base
    group by 1, 2
)

select
    *,
    rank() over (order by revenue_last_6_months desc) as revenue_rank
from agg
