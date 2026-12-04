{{
    config(
        materialized='incremental',
        unique_key='sk_dim_worker',
        post_hook=["{{ umicore_utils.add_dummy_row(this) }}", "{{ apply_mask_filter('worker_name') }}", "{{ apply_mask_filter('father_name') }}", "{{ apply_mask_filter('employee_manager_id') }}"]
    )
}}
-- depends_on: {{ ref('int_masking') }}

{% set src_query %}
select worker_code
  , worker_name
  , father_name
  , division_code
  , gang_code
  , gang_name
  , phyle_name
  , job_code
  , employee_status_code
  , employment_type
  , employee_skill_level
  , employee_manager_id
  , row_valid_from
  , row_valid_to
  , row_updated_at
from {{ ref('int_worker_job') }}
where {{ umicore_utils.get_default_incremental_predicate() }}
and employee_status_code = 'A'
{% endset %}

{{
    umicore_utils.adp_dim(
        src_query=src_query,
        get_latest_records=true,
        pk_cols=['worker_code']
    )
}}
