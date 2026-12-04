{% macro adp_dim(src_query, pk_cols, get_latest_records=true) -%}
    {%- set sk_col = umicore_utils.get_sk_column_name(this.identifier) -%}
    {%- set keystore = umicore_utils.get_keystore_relation(this) -%}
    {%- set key_expr = umicore_utils.create_delimited_key_col(pk_cols) -%}
    {%- if execute and flags.WHICH in ('run', 'build') -%}
        {%- do run_query('create schema if not exists ' ~ keystore.database ~ '.' ~ keystore.schema) -%}
        {%- do run_query('create table if not exists ' ~ keystore ~ ' (source_key_columns varchar, source_key varchar, ' ~ sk_col ~ ' varchar)') -%}
        {%- set insert_sql -%}
            insert into {{ keystore }}
            select distinct '{{ pk_cols | join(",") }}', k.source_key, md5(k.source_key)
            from (select {{ key_expr }} as source_key from ( {{ src_query }} ) as s) as k
            where k.source_key not in (select source_key from {{ keystore }})
        {%- endset -%}
        {%- do run_query(insert_sql) -%}
    {%- endif %}
with source_records as (
    {{ src_query }}
){% if get_latest_records %},

latest_records as (
    {{ umicore_utils.get_latest_records('source_records', pk_cols) }}
){% endif %},

keyed as (
    select {{ key_expr }} as source_key, *
    from {{ 'latest_records' if get_latest_records else 'source_records' }}
)

select
    md5(source_key) as {{ sk_col }},
    * exclude (source_key)
from keyed
{%- endmacro %}
