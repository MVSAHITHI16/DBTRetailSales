-- Singular test: fails the build if any month/customer/product row shows
-- negative revenue (a sign a refund/return leaked past the status filter
-- upstream). Returning zero rows = pass.

select *
from {{ ref('customer_product_revenue') }}
where monthly_revenue < 0
