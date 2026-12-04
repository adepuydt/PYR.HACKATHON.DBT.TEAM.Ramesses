{% macro get_default_incremental_predicate(incremental_col="row_updated_at", table_alias=None, is_scd_type_two=true) -%}
    {%- set p = (table_alias ~ '.') if table_alias else '' -%}
    {%- if is_incremental() -%}
        {%- if is_scd_type_two -%}
            greatest({{ p }}{{ incremental_col }}, coalesce({{ p }}row_valid_to, {{ p }}{{ incremental_col }}))
                > coalesce((select max({{ incremental_col }}) from {{ this }}), timestamp '1900-01-01')
        {%- else -%}
            {{ p }}{{ incremental_col }} > coalesce((select max({{ incremental_col }}) from {{ this }}), timestamp '1900-01-01')
        {%- endif -%}
    {%- else -%}
        1=1
    {%- endif -%}
{%- endmacro %}
