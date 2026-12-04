{{
    config(
        materialized='table'
    )
}}

with loc as (
    select *
    from {{ ref('raw_sdp_location') }}
    where row_valid_to is null
)

select distinct
    location_key
  , location_code
  , location_name
  , location_type
  , location_system_path
  , depth
  , parent_location_id
  , pharaoh_id
  , royal_person_id
  , planned_courses
  , planned_blocks
  , status
  , chamber_type
  , is_secret_ind
  , entrance_location
  , substring(location_system_path, charindex('\', location_system_path) + 1, length(location_system_path)) as path_lvl2
  , case when depth >= 2 then substring(path_lvl2, 1, case when charindex('\', path_lvl2) = 0 then length(path_lvl2) else charindex('\', path_lvl2) - 1 end) end as site_name
  , substring(path_lvl2, charindex('\', path_lvl2) + 1, length(path_lvl2)) as path_lvl3
  , case when depth >= 3 then substring(path_lvl3, 1, case when charindex('\', path_lvl3) = 0 then length(path_lvl3) else charindex('\', path_lvl3) - 1 end) end as pyramid_name
  , case when location_type = 'Pyramid' then location_key when depth = 4 then parent_location_id end as pyramid_location_key
  , row_valid_from
  , row_valid_to
  , row_updated_at
from loc
where depth < 4 or location_type = 'Chamber'
