{{
  config(
    materialized = 'incremental'
    )
}}

select *
from {{ source('sdp_smer', 'sdp_block_delivery') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
