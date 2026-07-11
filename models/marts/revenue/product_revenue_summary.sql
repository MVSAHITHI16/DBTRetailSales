-- One row per product: total revenue and reach across the customer base
-- over the trailing window. Mirrors customer_revenue_summary but sliced
-- the other way, for the "which products are carrying the business" tile.

with base as (
    select * from {{ ref('customer_product_revenue') }}
),

agg as (
    select
        product_id,
        product_name,
        product_category,
        sum(monthly_revenue)         as revenue_last_6_months,
        count(distinct customer_id)  as unique_customers,
        sum(monthly_orders)          as total_orders
    from base
    group by 1, 2, 3
)

select
    *,
    rank() over (order by revenue_last_6_months desc) as revenue_rank
from agg
