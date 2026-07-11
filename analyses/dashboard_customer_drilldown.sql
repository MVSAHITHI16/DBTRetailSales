-- Tile: "Revenue by product for a single customer" (used when a user
-- clicks a customer in the top-customers tile). Parameterize customer_id
-- in your BI tool.

select
    product_name,
    revenue_month,
    monthly_revenue,
    monthly_units,
    monthly_orders
from {{ ref('customer_product_revenue') }}
where customer_id = {{ "{{customer_id}}" }}
order by revenue_month
