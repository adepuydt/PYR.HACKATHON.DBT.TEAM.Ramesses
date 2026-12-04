{% macro get_audit_columns(is_built_on_source_snapshot=false, table_alias=None, is_type_two=true) -%}
    {%- set p = (table_alias ~ '.') if table_alias else '' -%}
    {%- if is_built_on_source_snapshot -%}
    {{ p }}dbt_valid_from as row_valid_from,
    {{ p }}dbt_valid_to as row_valid_to,
    {{ p }}dbt_scd_id as row_scd_id,
    {{ p }}dbt_updated_at as row_updated_at,
    {%- else -%}
    {{ p }}row_valid_from,
    {{ p }}row_valid_to,
    {{ p }}row_scd_id,
    {{ p }}row_updated_at,
    {%- endif %}
    cast(current_timestamp as timestamp) as row_processed_at
{%- endmacro %}
