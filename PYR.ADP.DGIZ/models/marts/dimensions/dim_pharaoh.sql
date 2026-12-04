{{
    config(
        materialized='table',
        post_hook=["{{ umicore_utils.add_dummy_row(this) }}"]
    )
}}

{% set src_query %}
select pharaoh_id
  , name as pharaoh_name
  , greek_name
  , horus_name
  , dynasty
  , reign_start_bc
  , reign_end_bc
  , father_pharaoh_id
  , capital
  , cast('1900-01-01' as timestamp) as row_valid_from
  , cast(null as timestamp) as row_valid_to
  , cast('1900-01-01' as timestamp) as row_updated_at
from {{ ref('pharaoh') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.adp_dim(
        src_query=src_query,
        get_latest_records=true,
        pk_cols=['pharaoh_id']
    )
}}
