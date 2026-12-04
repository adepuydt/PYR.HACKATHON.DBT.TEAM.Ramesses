{{
    config(
        materialized='incremental',
        unique_key='injury_scd_id'
    )
}}
with src as (
    select "Injury Id" AS injury_key,
	"Version" AS version,
	"Worker" AS worker_code,  
	"Physician" as physician_code
      , "Injury Type" as injury_type_code
      , "Body Part" as body_part
      , "Cause" as cause
      , "Location" as location_code
      , "Injured On" as injured_on
      , "Treatment" as treatment
      , "Days Lost" as days_lost
      , "Outcome" as outcome
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_exinj02_injury_register') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['injury_key', 'row_updated_at']) }} as injury_scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
