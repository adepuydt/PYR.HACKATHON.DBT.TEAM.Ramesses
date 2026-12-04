{{
    config(
        materialized='table'
    )
}}

select code as ration_type_code
  , name
  , unit
  , deben_per_unit
  , "order"
from {{ ref('ration_type') }}
