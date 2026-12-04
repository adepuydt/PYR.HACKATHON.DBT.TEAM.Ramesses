{{
    config(
        materialized='incremental'
    )
}}

{% set src_query %}
select r.ration_line_key
  , r.version
  , r.worker_code
  , r.decade as egyptian_date
  , r.ration_type_code
  , r.quantity::double as quantity_num
  , quantity_num * rt.deben_per_unit as value_deben
  , r.issued_by_code
  , r.row_updated_at
from {{ ref('raw_sdp_ration_distribution') }} r
left join {{ ref('raw_sdp_ration_type') }} rt on rt.ration_type_code = r.ration_type_code
where {{ umicore_utils.get_default_incremental_predicate(table_alias='r') }}
and r.row_valid_to is null
and r.is_deleted_ind = false
{% endset %}

{{
    umicore_utils.adp_fct(
        src_query=src_query,
        dimensions=['dim_worker', 'dim_days', 'dim_ration_type']
    )
}}
