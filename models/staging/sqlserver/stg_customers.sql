-- One row per customer ACCOUNT (a company, not an individual person),
-- straight off SQL Server, just cleaned up: renamed to snake_case,
-- typed, no business logic yet.

with source as (
    select * from {{ source('sqlserver', 'Customers') }}
),

renamed as (
    select
        CustomerId                  as customer_id,
        trim(CustomerName)          as customer_name,
        lower(trim(Email))          as email,
        Country                     as country,
        cast(CreatedDate as date)   as customer_since_date
    from source
)

select * from renamed
