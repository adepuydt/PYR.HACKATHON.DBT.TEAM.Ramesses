{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_smer', 'sdp_location') }}
