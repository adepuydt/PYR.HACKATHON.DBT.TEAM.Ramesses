{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_sgrn', 'sdp_exinj02_injury_register') }}
