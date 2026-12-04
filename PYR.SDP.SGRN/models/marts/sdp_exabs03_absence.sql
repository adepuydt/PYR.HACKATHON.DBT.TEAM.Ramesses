{{
    config(
        materialized='incremental'  , 
        unique_key='absence_scd_id'
    )
}}

{% set src_query %}
select absence_scd_id
  , "Absence Id" as absence_key
  , "Worker" as worker_code
  , "Absent On" as absent_on
  , "Reason" as reason_code
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_exabs03_absence") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["absence_key"]  , 
    )
}}
