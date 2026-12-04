{{
    config(
        materialized='incremental'  ,
        unique_key='scd_id'
    )
}}

{% set src_query %}
select scd_id
  , hlp_block_delivery_division_key
  , block_delivery_key
  , division_code
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_hlp_block_delivery_division") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  ,
        delete_timestamp_required=true  ,
        pk_cols=["hlp_block_delivery_division_key"]  ,
    )
}}
