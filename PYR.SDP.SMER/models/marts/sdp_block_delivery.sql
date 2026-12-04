{{
    config(
        materialized='incremental'  , 
        unique_key='scd_id'
    )
}}

{% set src_query %}
select scd_id
  , block_delivery_key
  , record_no
  , date_created
  , date_modified
  , is_deleted_ind
  , pyramid_id
  , location_id
  , quarry_id
  , material_code
  , division_code
  , ledger_ref
  , block_count
  , weight
  , delivered_on
  , placed_course
  , placed_on
  , created_by_id
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_block_delivery") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["block_delivery_key"]  , 
    )
}}
