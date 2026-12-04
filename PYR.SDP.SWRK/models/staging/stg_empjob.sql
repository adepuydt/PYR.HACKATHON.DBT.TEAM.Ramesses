{{
    config(
        materialized='incremental',
        unique_key='job_scd_id'
    )
}}
with src as (
    select {{dbt_utils.generate_surrogate_key(["userId","startDate","seqNumber"])}} as job_id
      , userId as user_code
      , {{epoch_to_date('startDate')}} as job_start_date
      , {{epoch_to_date('endDate')}} as job_end_date
      , seqNumber::int as job_seq_num
      , division as division_code -- description in fodivision table, field "name_defaultValue"
      , managerId as employee_manager_id
      , jobCode as job_code
      , emplStatus as employee_status_code -- A = active, T = terminated
      , employmentType as employment_type
      , customString13 as employee_skill_level -- used for the ration scale
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_empjob') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['job_id', 'row_updated_at']) }} as job_scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
