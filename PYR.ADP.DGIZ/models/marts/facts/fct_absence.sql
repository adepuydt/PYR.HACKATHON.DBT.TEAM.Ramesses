{{
    config(
        materialized='incremental'
    )
}}

{% set src_query %}
select absence_key,
    worker_code,
    absent_on as egyptian_date,
    reason_code as absence_reason_code,
    row_updated_at
from {{ ref('raw_sdp_absence') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
and row_valid_to is null
{% endset %}

{{
    umicore_utils.adp_fct(
        src_query=src_query,
        dimensions=['dim_worker', 'dim_days', 'dim_absence_reason']
    )
}}
