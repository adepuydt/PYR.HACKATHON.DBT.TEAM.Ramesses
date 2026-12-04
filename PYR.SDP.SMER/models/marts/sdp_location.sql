{{
    config(
        materialized='incremental'  , 
        unique_key='scd_id'
    )
}}

{% set src_query %}
select scd_id
  , location_key
  , location_name
  , location_description
  , location_code
  , location_type
  , location_system_path
  , depth
  , parent_location_id
  , pharaoh_id
  , owner_type
  , royal_person_id
  , base_cubits
  , height_cubits
  , planned_courses
  , planned_blocks
  , status
  , chamber_type
  , is_secret_ind
  , entrance_location
  , is_deleted_ind
  , date_created
  , date_modified
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_location") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["location_key"]  , 
    )
}}
