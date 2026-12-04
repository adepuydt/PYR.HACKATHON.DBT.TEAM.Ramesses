{{
    config(
        materialized='incremental'  , 
        unique_key='ration_line_scd_id'
    )
}}

{% set src_query %}
select ration_line_scd_id
  , ration_line_key
  , version
  , worker_code
  , decade -- first day of the ten-day week
  , ration_type_code
  , quantity
  , issued_by_code
  , is_deleted_ind
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_exrtn01_ration_distribution") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["ration_line_key"]  , 
    )
}}
