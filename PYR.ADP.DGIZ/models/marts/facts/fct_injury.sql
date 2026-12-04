{{
    config(
        materialized='incremental',
        unique_key='injury_key'
    )
}}

{% set src_query %}
select inj.injury_key
  , inj.version
  , inj.worker_code
  , inj.physician_code
  , inj.injury_type_code
  , inj.body_part
  , inj.cause
  , loc.location_key
  , inj.injured_on as egyptian_date
  , inj.treatment
  , cast(inj.days_lost as int) as days_lost
  , case inj.injury_type_code
        when 'FRACTURE' then true
        when 'CRUSH' then true
        when 'FATAL' then true
        when 'CUT' then false
        when 'BURN' then false
        when 'STING' then false
    end as is_lost_time
  , inj.outcome
  , inj.row_updated_at
from {{ ref('raw_sdp_injury_register') }} inj
left join {{ ref('int_location') }} loc on loc.location_code = inj.location_code
where {{ umicore_utils.get_default_incremental_predicate(table_alias='inj') }}
and inj.row_valid_to is null
{% endset %}

{{
    umicore_utils.adp_fct(
        src_query=src_query,
        dimensions=['dim_worker', 'dim_location', 'dim_days', 'dim_injury_type']
    )
}}
