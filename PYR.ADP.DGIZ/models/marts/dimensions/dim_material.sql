{{
    config(
        materialized='incremental',
        unique_key='sk_dim_material',
        post_hook=["{{ umicore_utils.add_dummy_row(this) }}"]
    )
}}

{% set src_query %}
select material_code
  , material_name
  , density_t_per_m3
  , origin
  , cast('1900-01-01' as timestamp) as row_valid_from
  , cast(null as timestamp) as row_valid_to
  , cast('1900-01-01' as timestamp) as row_updated_at
from {{ ref('material') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.adp_dim(
        src_query=src_query,
        get_latest_records=true,
        pk_cols=['material_code']
    )
}}
