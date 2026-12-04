{{
    config(
        materialized='incremental'  , 
        unique_key='scd_id'
    )
}}

{% set src_query %}
select scd_id
  , Id as tomb_inventory_key
  , LocationId as location_id
  , GraveGoodType as grave_good_type
  , RoyalPersonId as royal_person_id
  , PlacedOn as placed_on
  , ItemCount as item_count
  , MaterialCode as material_code
  , ValueDeben as value
  , Comments as comment
  , Deleted as is_deleted_ind
  , DateCreated as date_created
  , DateModified as date_modified
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_tomb_inventory") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["tomb_inventory_key"]  , 
    )
}}
