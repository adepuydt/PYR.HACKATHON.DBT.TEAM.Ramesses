{{
    config(
        materialized='incremental'  , 
        unique_key='job_scd_id'
    )
}}

{% set src_query %}
select job_scd_id
  , job_id
  , user_code
  , job_start_date
  , job_end_date
  , job_seq_num
  , division_code -- description in fodivision table, field "name_defaultValue"
  , employee_manager_id
  , job_code
  , employee_status_code -- A = active, T = terminated
  , employment_type
  , employee_skill_level -- used for the ration scale
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_empjob") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["job_id"]  , 
    )
}}
