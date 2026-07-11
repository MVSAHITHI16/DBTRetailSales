-- The core table for "how much did each customer spend on each product,
-- month by month, over the last N months."
-- Grain: customer x product x month.
-- This is what the dashboard's revenue-by-customer-by-product view reads from.

with monthly as (
    select * from {{ ref('int_customer_product_monthly') }}
),

customers as (
    select * from {{ ref('customers') }}
),

products as (
    select * from {{ ref('products') }}
)

select
    monthly.customer_id,
    customers.customer_name,
    monthly.product_id,
    products.product_name,
    products.product_category,
    monthly.revenue_month,
    monthly.monthly_revenue,
    monthly.monthly_units,
    monthly.monthly_orders
from monthly
left join customers
    on monthly.customer_id = customers.customer_id
left join products
    on monthly.product_id = products.product_id
