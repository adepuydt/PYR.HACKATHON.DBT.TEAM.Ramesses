{% macro get_latest_records(incremental_cte, pk_cols) -%}
    select *
    from {{ incremental_cte }}
    qualify row_number() over (partition by {{ pk_cols | join(', ') }} order by row_valid_from desc) = 1
{%- endmacro %}
