# Revenue Analytics

Customer-level revenue by product, trailing 6 months, feeding a dashboard.
Source system: SQL Server (order management). Transform/warehouse layer: Databricks.

## Architecture

```
SQL Server (OLTP)                 Databricks (lakehouse)                 Dashboard
┌─────────────────┐   Lakehouse   ┌──────────────────────────┐          ┌─────────────┐
│ Customers        │  Federation  │ staging                   │   dbt    │ Power BI /  │
│ Products         │  or nightly  │  stg_customers            │   run    │ Tableau /   │
│ Orders           │  ADF/Fivetran│  stg_products             │  ────►   │ Databricks  │
│ OrderLines       │  ingestion   │  stg_orders               │          │ SQL         │
└─────────────────┘  ──────────► │  stg_order_items          │          │ dashboards  │
                                  │                            │          └─────────────┘
                                  │ intermediate (ephemeral)   │
                                  │  int_order_line_revenue    │
                                  │  int_customer_product_     │
                                  │    monthly                 │
                                  │                            │
                                  │ marts.revenue (tables)     │
                                  │  customers                 │
                                  │  products                  │
                                  │  customer_product_revenue  │
                                  │  customer_revenue_summary  │
                                  │  product_revenue_summary   │
                                  └──────────────────────────┘
```

Raw SQL Server tables land in Databricks (Unity Catalog) either through
**Lakehouse Federation** (query SQL Server live, no copy) or a scheduled
**ADF/Fivetran** ingestion job. Either way, dbt only ever talks to Databricks —
it never connects to SQL Server directly. If you'd rather run dbt straight
against SQL Server instead (no Databricks in the picture), see the commented
block in `profiles.yml.example` for the `dbt-sqlserver` adapter — the models
themselves don't need to change, just the target.

## Why the mart tables are named the way they are

`stg_` and `int_` prefixes stay in the staging/intermediate layers because
those are internal pipeline plumbing — nobody outside the data team queries
them. The **mart layer is what the dashboard and any analyst actually
touches**, so those tables are named the way a person would say them out
loud, not `dim_customer` / `fct_revenue`:

| Table | Grain | What it answers |
|---|---|---|
| `customers` | 1 row per customer **account/company** (not an individual person) | Who is this customer? |
| `products` | 1 row per product | What is this product? |
| `customer_product_revenue` | 1 row per customer × product × month | How much did account X spend on product Y in month Z? |
| `customer_revenue_summary` | 1 row per customer account | Which accounts are my best customers, last 6 months? |
| `product_revenue_summary` | 1 row per product | Which products are carrying the business? |

**Note on grain:** "customer" here means an account/company that can buy
multiple products, not an individual contact person. If your SQL Server
`Customers` table actually stores individual buyer contacts under an
account (e.g. a `AccountId` + `ContactId` split), let me know — that
changes the staging grain and needs an extra `accounts` table above
`customers`.

## The 6-month window is one variable, not five hardcoded numbers

`dbt_project.yml` sets `months_of_history: 6`. Every model that needs "how
far back" asks the `months_back()` macro (in `macros/months_back.sql`),
which reads that var. Want 12 months instead? Change the var once.

## Project layout

```
models/
  staging/sqlserver/     1:1 with SQL Server tables, cleaned & renamed
  intermediate/          ephemeral joins/aggregations, not queried directly
  marts/revenue/         business-facing tables the dashboard reads
analyses/                dashboard tile queries, version-controlled, not materialized
tests/                   custom data quality tests (e.g. no negative revenue)
macros/                  shared logic (the rolling-window date macro)
```

## Running it

```bash
pip install dbt-databricks
cp profiles.yml.example ~/.dbt/profiles.yml   # fill in env vars, don't commit real one
dbt deps
dbt build          # runs models + tests
dbt docs generate && dbt docs serve   # browsable lineage graph
```

## Dashboard

`analyses/` holds the exact SQL for each dashboard tile (top customers,
revenue trend per product, per-customer drilldown). `dbt compile` turns
these into plain SQL you paste into Databricks SQL, Power BI, or Tableau —
they stay in git and in sync with the model layer instead of living as
copy-pasted SQL nobody owns.

## Data quality

- Standard `unique` / `not_null` / `relationships` tests on every staging
  and mart primary/foreign key (see the `_*.yml` files next to each model).
- `tests/assert_no_negative_revenue.sql` — a custom singular test that
  fails the build if a refund/return ever leaks past the status filter.

## Next steps worth considering

- Add a `snapshots/` entry on `stg_customers` if you need to track
  customer attribute changes over time (e.g. country reassignment).
- If revenue needs to be sliced by currency, add an FX-normalization step
  in `int_order_line_revenue.sql` before it fans out further downstream.
