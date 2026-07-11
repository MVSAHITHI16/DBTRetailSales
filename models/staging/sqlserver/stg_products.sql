-- One row per product/SKU the business owns.

with source as (
    select * from {{ source('sqlserver', 'Products') }}
),

renamed as (
    select
        ProductId               as product_id,
        trim(ProductName)       as product_name,
        ProductCategory         as product_category,
        cast(LaunchDate as date) as product_launch_date
    from source
)

select * from renamed
