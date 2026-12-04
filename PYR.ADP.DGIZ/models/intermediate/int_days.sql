{{
    config(
        materialized='table'
    )
}}

with dates as (
    select distinct delivered_on as egyptian_date
    from {{ ref('raw_sdp_block_delivery') }}
    union
    select distinct placed_on
    from {{ ref('raw_sdp_block_delivery') }}
),

parts as (
    select egyptian_date
      , try_cast(replace(split_part(egyptian_date, '-', 1), 'Y', '') as integer) as egyptian_year
      , split_part(egyptian_date, '-', 2) as season
      , try_cast(split_part(egyptian_date, '-', 3) as integer) as month_no
      , try_cast(split_part(egyptian_date, '-', 4) as integer) as day
    from dates
    where egyptian_date is not null
)

select parts.egyptian_date
  , parts.egyptian_year
  , parts.season
  , parts.month_no
  , parts.day
  , (cal.season_order - 1) * 120 + (parts.month_no - 1) * 30 + parts.day as day_of_year
  , 'Y' || parts.egyptian_year || ' ' || parts.season as period
from parts
left join {{ ref('calendar_month') }} cal
    on cal.season = parts.season
    and cal.month_in_season = parts.month_no
