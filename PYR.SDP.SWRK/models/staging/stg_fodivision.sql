{{
    config(
        materialized='incremental',
        unique_key='division_scd_id'
    )
}}
WITH Src AS (
    SELECT externalCode as division_code
      , name_defaultValue as division_name
      , cust_phyle as phyle_name
      , cust_gangCode as gang_code
      , cust_gangName as gang_name
      , cust_crew as crew_name
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    FROM {{ ref('snap_fodivision') }}
)


select  *
, {{ dbt_utils.generate_surrogate_key(['division_code', 'row_updated_at']) }} as division_scd_id
from Src
where {{ umicore_utils.get_default_incremental_predicate() }}