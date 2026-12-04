{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_swrk', 'sdp_division') }}
