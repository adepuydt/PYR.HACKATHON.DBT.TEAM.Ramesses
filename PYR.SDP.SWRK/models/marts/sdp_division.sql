{{
    config(
        materialized='incremental'  , 
        unique_key='division_scd_id'
    )
}}

{% set src_query %}
select division_scd_id
  , division_code
  , division_name
  , phyle_name
  , gang_code
  , gang_name
  , crew_name
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_fodivision") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["division_code"]  , 
    )
}}
