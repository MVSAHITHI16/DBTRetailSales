-- The customer master. What a business person means when they say "a customer."

select
    customer_id,
    customer_name,
    email,
    country,
    customer_since_date
from {{ ref('stg_customers') }}
