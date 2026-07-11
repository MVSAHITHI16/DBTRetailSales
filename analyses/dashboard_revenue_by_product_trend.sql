-- Tile: "Monthly revenue trend per product, last 6 months" (line chart)

select
    product_name,
    revenue_month,
    sum(monthly_revenue) as revenue
from {{ ref('customer_product_revenue') }}
group by 1, 2
order by 1, 2
