-- One row per order header.

with source as (
    select * from {{ source('sqlserver', 'Orders') }}
),

renamed as (
    select
        OrderId                 as order_id,
        CustomerId               as customer_id,
        cast(OrderDate as date)  as order_date,
        OrderStatus              as order_status
    from source
)

select * from renamed
