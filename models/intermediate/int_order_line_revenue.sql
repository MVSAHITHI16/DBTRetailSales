-- Grain: one row per order line.
-- Joins lines to their order header and turns qty * price into revenue.
-- Cancelled/refunded orders are dropped here, once, so nothing downstream
-- has to remember to exclude them.

with order_lines as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

joined as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        order_lines.product_id,
        order_lines.quantity,
        order_lines.unit_price,
        order_lines.quantity * order_lines.unit_price as line_revenue
    from order_lines
    inner join orders
        on order_lines.order_id = orders.order_id
    where orders.order_status not in ('Cancelled', 'Refunded')
)

select * from joined
