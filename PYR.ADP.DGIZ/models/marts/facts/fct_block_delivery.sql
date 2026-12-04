{{
    config(
        materialized='incremental',
        post_hook=["{{ apply_row_filter_bu(this) }}"]
    )
}}
-- depends_on: {{ ref('hlp_rls') }}

{% set src_query %}
select block_delivery_key
  , record_no
  , ledger_ref
  , location_id as location_key
  , pyramid_id as pyramid_location_key
  , quarry_id as quarry_location_key
  , division_code
  , material_code
  , delivered_on as egyptian_date
  , placed_on
  , created_by_id as worker_code
  , block_count::int as block_count
  , weight
  , placed_course
  , row_updated_at
from {{ ref('raw_sdp_block_delivery') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
and row_valid_to is null
and is_deleted_ind = 'False'
{% endset %}

{{
    umicore_utils.adp_fct(
        src_query=src_query,
        dimensions=['dim_location', 'dim_division', 'dim_material', 'dim_days', 'dim_worker']
    )
}}
