{{
    config(
        materialized='incremental',
        unique_key='sk_dim_division',
        post_hook=["{{ umicore_utils.add_dummy_row(this) }}"]
    )
}}

{% set src_query %}
SELECT division_code
  , division_name
  , phyle_name
  , gang_code
  , gang_name
  , crew_name
  , row_valid_from
  , row_valid_to
  , row_updated_at
FROM {{ ref('raw_sdp_division') }}
WHERE {{ umicore_utils.get_default_incremental_predicate() }}
and row_valid_to is null
{% endset %}

{{
    umicore_utils.adp_dim(
        src_query=src_query,
        get_latest_records=true,
        pk_cols=['division_code']
    )
}}
