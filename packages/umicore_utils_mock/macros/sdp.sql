{% macro sdp(src_query, pk_cols, delete_timestamp_required=false, get_latest_records=false) -%}
    {%- set final_cte = 'latest_records' if get_latest_records else 'source_records' -%}
    {%- set pk = pk_cols | join(', ') -%}
with source_records as (
    {{ src_query }}
){% if get_latest_records %},

latest_records as (
    {{ umicore_utils.get_latest_records('source_records', pk_cols) }}
){% endif %}

select
    *{% if delete_timestamp_required %},
    case
        when sum(case when row_valid_to is null then 1 else 0 end) over (partition by {{ pk }}) = 0
            then max(row_valid_to) over (partition by {{ pk }})
    end as row_deleted_at{% endif %}
from {{ final_cte }}
{%- endmacro %}
