{{
    config(
        materialized='table'
    )
}}

with kpi_target as (
    select *
      , TRIM(SPLIT_PART(organisation_unit, '-', 1)) as organisation_unit_code
    from {{ ref('kpi_target') }}
)

select t.kpi_target_key
  , t.kpi_name
  , t.organisation_unit_type
  , t.organisation_unit_code
  , t.period
  , t.kpi_target_value
  , coalesce(l.sk_dim_location, d.sk_dim_division, p.sk_dim_location, '_Invalid') as sk_organisation_unit
from kpi_target t
left join {{ ref('dim_location') }} l
    on t.organisation_unit_type = 'PYR' and l.location_code = t.organisation_unit_code
left join {{ ref('dim_division') }} d
    on t.organisation_unit_type = 'GANG' and d.gang_code = t.organisation_unit_code
left join {{ ref('dim_location') }} p
    on t.organisation_unit_type = 'KINGDOM' and p.pharaoh_id = t.organisation_unit_code and p.location_type = 'Pyramid'
