{{
    config(
        materialized='incremental',
        unique_key='absence_scd_id'
    )
}}
with src as (
    select *
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_exabs03_absence') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['"Absence Id"', 'row_updated_at']) }} as absence_scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
