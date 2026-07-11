-- The customer master. Grain = one account/company (not an individual
-- contact person) — what your sales/CS team means when they say "a customer."

select
    customer_id,
    customer_name,
    email,
    country,
    customer_since_date
from {{ ref('stg_customers') }}
