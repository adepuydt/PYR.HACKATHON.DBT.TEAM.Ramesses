{{
    config(
        materialized='incremental',
        unique_key='scd_id'
    )
}}
with src as (
    select Id as block_delivery_key
      , RecordNo as record_no
      , DateCreated::timestamp as date_created
      , DateModified::timestamp as date_modified
      , Deleted as is_deleted_ind
      , PyramidId as pyramid_id
      , LocationId as location_id
      , QuarryId as quarry_id
      , MaterialCode as material_code
      , DivisionCode as division_code
      , LedgerRef as ledger_ref
      , BlockCount as block_count
      , Weight::double as weight
      , DeliveredOn as delivered_on
      , PlacedCourse as placed_course
      , PlacedOn as placed_on
      , CreatedById as created_by_id
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_worksmgmt_blockdeliveryobject') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['block_delivery_key', 'row_updated_at']) }} as scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
