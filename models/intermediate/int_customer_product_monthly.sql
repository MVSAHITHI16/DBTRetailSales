-- Grain: one row per customer, per product, per calendar month.
-- This is the workhorse table everything in the revenue mart rolls up from.
-- The 6-month window is controlled by the `months_of_history` var in
-- dbt_project.yml — bump it there, not here.

with revenue as (
    select * from {{ ref('int_order_line_revenue') }}
),

windowed as (
    select *
    from revenue
    where order_date >= {{ months_back(var('months_of_history')) }}
),

monthly as (
    select
        customer_id,
        product_id,
        date_trunc('month', order_date) as revenue_month,
        sum(line_revenue)               as monthly_revenue,
        sum(quantity)                   as monthly_units,
        count(distinct order_id)        as monthly_orders
    from windowed
    group by 1, 2, 3
)

select * from monthly
