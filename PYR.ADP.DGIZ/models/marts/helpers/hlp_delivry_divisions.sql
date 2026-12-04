{{
    config(
        materialized='incremental'
    )
}}

select {{ dbt_utils.generate_surrogate_key(['block_delivery_key', 'division_code']) }} as hlp_delivery_division_key
  , block_delivery_key
  , division_code
  , row_valid_from
  , row_valid_to
  , row_updated_at
from {{ ref('raw_sdp_hlp_block_delivery_division') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
