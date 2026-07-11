-- The product catalog. One row per product you sell.

select
    product_id,
    product_name,
    product_category,
    product_launch_date
from {{ ref('stg_products') }}
