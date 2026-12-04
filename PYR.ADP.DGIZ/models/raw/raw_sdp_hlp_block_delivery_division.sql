{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_smer', 'sdp_hlp_block_delivery_division') }}
