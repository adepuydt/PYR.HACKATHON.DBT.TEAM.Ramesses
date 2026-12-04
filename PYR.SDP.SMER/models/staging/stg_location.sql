{{
    config(
        materialized='incremental',
        unique_key='scd_id'
    )
}}
with src as (
    select Id as location_key
      , {{ clean_location_name('Name') }} as location_name
      , Description as location_description
      , LocationCode as location_code
      , LocationType as location_type
      , Path as location_system_path
      , Depth::int as depth
      , ParentLocationId as parent_location_id
      , PharaohId as pharaoh_id
      , OwnerType as owner_type
      , RoyalPersonId as royal_person_id
      , BaseCubits as base_cubits
      , HeightCubits as height_cubits
      , PlannedCourses as planned_courses
      , PlannedBlocks as planned_blocks
      , Status as status
      , ChamberType as chamber_type
      , IsSecret as is_secret_ind
      , EntranceLocation as entrance_location
      , Deleted as is_deleted_ind
      , DateCreated::timestamp as date_created
      , DateModified::timestamp as date_modified
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_syslocationentity') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['location_key', 'row_updated_at']) }} as scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
