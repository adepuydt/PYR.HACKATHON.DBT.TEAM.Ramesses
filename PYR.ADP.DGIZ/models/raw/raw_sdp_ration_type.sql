{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_sgrn', 'sdp_ration_type') }}
