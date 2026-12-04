{#
    Creates the masking function. Members of the masking list see the value, everybody else sees a hash.
    Locally the current user is the GIZA_USER environment variable (Databricks: current_user()).
#}
{% macro create_mask_filter() %}
    {%- set current_user = env_var('GIZA_USER', 'W0002') -%}
    {%- set is_member = 0 -%}
    {%- if execute -%}
        {%- set members = run_query("select id from " ~ this ~ " order by id").columns[0].values() -%}
        {%- do log("mask filter: current user " ~ current_user ~ ", unmasked for " ~ (members | join(', ')), info=True) -%}
        {%- set is_member = 1 if current_user in members else 0 -%}
    {%- endif -%}
    {%- if is_member > 0 -%}
    create or replace macro mask_filter(column_value) as cast(column_value as varchar)
    {%- else -%}
    create or replace macro mask_filter(column_value) as sha256(cast(column_value as varchar))
    {%- endif -%}
{% endmacro %}
