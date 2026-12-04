{% macro adp_fct(src_query, dimensions=[]) -%}
    {%- set dummy = var('dummy_values')['string'] -%}
{%- for dim in dimensions %}
-- depends_on: {{ ref(dim) }}
{%- endfor %}
with source_records as (
    {{ src_query }}
)

select
    source_records.*
    {%- for dim in dimensions %}
    {%- set keystore = umicore_utils.get_keystore_relation(ref(dim)) -%}
    {%- set key_cols = umicore_utils.get_source_key_columns(keystore) -%}
    {%- set sk_col = umicore_utils.get_sk_column_name(dim) %},
    {% if key_cols | length > 0 -%}
    coalesce(ks{{ loop.index }}.{{ sk_col }}, {{ dummy }})
    {%- else -%}
    {{ dummy }}
    {%- endif %} as {{ sk_col }}
    {%- endfor %}
from source_records
{%- for dim in dimensions %}
    {%- set keystore = umicore_utils.get_keystore_relation(ref(dim)) -%}
    {%- set key_cols = umicore_utils.get_source_key_columns(keystore) -%}
    {%- if key_cols | length > 0 %}
left join {{ keystore }} as ks{{ loop.index }}
    on ks{{ loop.index }}.source_key = {{ umicore_utils.create_delimited_key_col(key_cols, 'source_records') }}
    {%- endif %}
{%- endfor %}
{%- endmacro %}
