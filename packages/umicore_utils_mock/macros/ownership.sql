{% macro set_table_owner_in_dev(principal) -%}
    {#- Databricks only: makes the data product owner group the owner of the table in dev. No-op locally. -#}
{%- endmacro %}

{% macro grant_manage_object(principal) -%}
    {#- Databricks only: grants MANAGE to the data product owner group. No-op locally. -#}
{%- endmacro %}
