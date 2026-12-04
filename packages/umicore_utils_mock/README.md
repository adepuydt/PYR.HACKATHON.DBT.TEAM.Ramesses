# umicore_utils (local mock)

A DuckDB stand-in for `dbt-umi-utils` 1.0.6, so the hackathon runs without Databricks. The macro names,
arguments and behaviour follow the real package:

| Macro | What it does |
| --- | --- |
| `get_default_incremental_predicate()` | On an incremental run: only rows changed since the last load. Any other run (table, first run, `--full-refresh`): `1=1`. |
| `get_audit_columns()` | `row_valid_from`, `row_valid_to`, `row_scd_id`, `row_updated_at` (renamed from `dbt_*` on snapshots) and `row_processed_at`. |
| `get_latest_records(cte, pk_cols)` | Latest version per key, by `row_valid_from`. |
| `sdp(src_query, pk_cols, delete_timestamp_required, get_latest_records)` | Standard SDP output; `row_deleted_at` is filled when the source deleted the record. |
| `adp_dim(src_query, pk_cols, get_latest_records)` | Dimension with surrogate key `sk_<model>` and a keystore table `<model>_keystore`. |
| `adp_fct(src_query, dimensions)` | Looks up `sk_<dim>` for every listed dimension by its business key; a missing key becomes the dummy value, never NULL. Does not set a `unique_key`. |
| `add_dummy_row(this)` | Post-hook: adds the unknown member (`sk_<model>` = dummy value) to a dimension. |
| `set_table_owner_in_dev(principal)`, `grant_manage_object(principal)` | No-ops locally. |

Differences with the real package: keys are `md5` hashes and the dummy row fills only the key column.

This is platform code. Do not change it during the hackathon.
