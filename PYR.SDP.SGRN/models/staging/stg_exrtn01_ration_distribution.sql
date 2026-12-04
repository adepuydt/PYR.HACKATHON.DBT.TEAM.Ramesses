{{
    config(
        materialized='incremental',
        unique_key='ration_line_scd_id'
    )
}}
with src as (
    select "Line Id" as ration_line_key
      , "Version" as version
      , "Worker" as worker_code
      , "Decade" as decade -- first day of the ten-day week
      , "Ration Type" as ration_type_code
      , "Quantity" as quantity
      , "Issued By" as issued_by_code
      , case "Deleted" when 'Yes' then true else false end as is_deleted_ind
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_exrtn01_ration_distribution') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['ration_line_key', 'row_updated_at']) }} as ration_line_scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
