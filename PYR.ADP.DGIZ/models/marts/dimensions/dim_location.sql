{{
    config(
        materialized='incremental',
        unique_key='sk_dim_location',
        post_hook=["{{ umicore_utils.add_dummy_row(this) }}", "{{ apply_mask_filter('entrance_location') }}"]
    )
}}
-- depends_on: {{ ref('int_masking') }}

{% set src_query %}
select location_key
  , location_code
  , location_name
  , location_type
  , site_name
  , pyramid_name
  , pyramid_location_key
  , pharaoh_id
  , royal_person_id
  , planned_courses
  , planned_blocks
  , status
  , chamber_type
  , is_secret_ind
  , entrance_location
  , row_valid_from
  , row_valid_to
  , row_updated_at
from {{ ref('int_location') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.adp_dim(
        src_query=src_query,
        get_latest_records=true,
        pk_cols=['location_key']
    )
}}
