{{
    config(
        materialized='table'
    )
}}

select code as injury_type_code
  , name
  , severity_band
  , counts_for_ltir
from {{ ref('injury_type') }}
