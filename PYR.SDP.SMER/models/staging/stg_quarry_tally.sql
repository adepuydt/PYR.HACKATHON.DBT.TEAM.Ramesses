{{
    config(
        materialized='incremental',
        unique_key='scd_id'
    )
}}
with src as (
    select Id as quarry_tally_key
      , QuarryId as quarry_id
      , DivisionCode as division_code
      , TallyOn as Day
      , BlocksCut as Blocks_Cut
      , BlocksBroken as BLOCKS_BROKEN
      , Deleted as is_deleted_ind
      , DateCreated::timestamp as date_created
      , DateModified::timestamp as date_modified
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_worksmgmt_quarrytallyobject') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['quarry_tally_key', 'row_updated_at']) }} as scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
