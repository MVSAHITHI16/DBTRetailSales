-- One row per line item on an order (the product-level detail).

with source as (
    select * from {{ source('sqlserver', 'OrderLines') }}
),

renamed as (
    select
        OrderLineId          as order_line_id,
        OrderId               as order_id,
        ProductId             as product_id,
        Quantity              as quantity,
        UnitPrice             as unit_price
    from source
)

select * from renamed
