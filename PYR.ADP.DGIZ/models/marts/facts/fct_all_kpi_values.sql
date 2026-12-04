{{
    config(
        materialized='view'
    )
}}

with blocks as (
    select l.location_code as organisation_unit_code
      , 'PYR' as organisation_unit_type
      , d.period
      , 'Blocks delivered' as kpi_name
      , sum(f.block_count) as kpi_value
    from {{ ref('fct_block_delivery') }} f
    join {{ ref('dim_location') }} l on l.sk_dim_location = f.sk_dim_location
    join {{ ref('dim_days') }} d on d.sk_dim_days = f.sk_dim_days
    group by all
),

injuries as (
    select w.gang_code as organisation_unit_code
      , 'GANG' as organisation_unit_type
      , d.period
      , 'Lost time injuries' as kpi_name
      , count(*) as kpi_value
    from {{ ref('fct_injury') }} f
    join {{ ref('dim_worker') }} w on w.sk_dim_worker = f.sk_dim_worker
    join {{ ref('dim_days') }} d on d.sk_dim_days = f.sk_dim_days
    where f.is_lost_time
    group by all
)

select k.*
  , t.kpi_target_value
from (
    select * from blocks
    union all
    select * from injuries
) k
left join {{ ref('fct_kpi_target_bu') }} t
    on t.kpi_name = k.kpi_name
    and t.organisation_unit_code = k.organisation_unit_code
    and t.period = k.period
