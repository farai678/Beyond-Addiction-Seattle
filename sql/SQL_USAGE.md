# Beyond Addiction Seattle — SQL usage

Author: Farai Amanda Murambadoro

This package contains the four original SQLite scripts extracted byte-for-byte from the SQL research backup, with no working database or query result tables.

## Files

- `database_schema.sql` — creates dimensions, fact tables and intervention table.
- `load_curated_tables.sql` — populates curated tables from staging tables. It clears existing curated tables in a transaction; run only on a dedicated, backed-up working database.
- `analytical_queries.sql` — ten analytical query definitions.
- `dashboard_views.sql` — sixteen reusable views for analytical and dashboard use.

The scripts require the staging tables, metadata and dimension records created by Notebook 05; they are not a standalone database installer. Use locally obtained, authorized inputs and run the notebook in order. The included script code is unchanged.

## Verification

All four scripts were checked using a temporary copy of the supplied SQLite research database: schema and curated-load execution passed; all ten analytical queries executed; all sixteen dashboard views could be queried; table counts reconciled, integrity check returned OK and foreign-key violations were zero. This verifies operation against the supplied database, not correctness of every research value or reproduction from raw source files.

## Responsible publication

The research database and generated result tables are deliberately omitted. Some outputs contain small subgroup counts, and the Healthy Youth Survey reporting-year discrepancy remains unresolved. Do not publish the working database, unreviewed query results, or generated dashboards without checking source terms, disclosure risk, suppression and interpretation. The SQL code itself contains query logic rather than the research records.
