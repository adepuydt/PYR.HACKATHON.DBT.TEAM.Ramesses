{{
    config(
        materialized='incremental',
        unique_key='scd_id'
    )
}}
with src as (
    select *
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_worksmgmt_tombinventoryobject') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['Id', 'row_updated_at']) }} as scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
