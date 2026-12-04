{{
  config(
    materialized = 'view'
    )
}}

select *
from {{ source('sdp_sgrn', 'sdp_exrtn01_ration_distribution') }}
