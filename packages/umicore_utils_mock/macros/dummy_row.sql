{% macro add_dummy_row(dim_relation=None) -%}
    {%- set rel = dim_relation if dim_relation is not none else this -%}
    {%- set sk_col = umicore_utils.get_sk_column_name(rel.identifier) -%}
    {%- set dummy = var('dummy_values')['string'] -%}
    insert into {{ rel }} ({{ sk_col }})
    select {{ dummy }}
    where not exists (select 1 from {{ rel }} where {{ sk_col }} = {{ dummy }})
{%- endmacro %}
