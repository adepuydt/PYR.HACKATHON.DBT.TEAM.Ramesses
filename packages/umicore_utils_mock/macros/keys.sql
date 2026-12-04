{% macro create_delimited_key_col(pk_cols, table_alias=None) -%}
    {%- set p = (table_alias ~ '.') if table_alias else '' -%}
    concat_ws('$@#!'{% for c in pk_cols %}, cast({{ p }}{{ c | trim }} as varchar){% endfor %})
{%- endmacro %}

{% macro get_sk_column_name(dim_name) -%}
    {{ return('sk_' ~ dim_name) }}
{%- endmacro %}

{% macro get_keystore_relation(dim_relation) -%}
    {{ return(api.Relation.create(database=dim_relation.database, schema=dim_relation.schema,
                                  identifier=dim_relation.identifier ~ '_keystore')) }}
{%- endmacro %}

{% macro keystore_exists(keystore) -%}
    {%- if not execute -%}
        {{ return(false) }}
    {%- endif -%}
    {%- set q -%}
        select count(*) from information_schema.tables
        where table_catalog = '{{ keystore.database }}'
          and table_schema = '{{ keystore.schema }}'
          and table_name = '{{ keystore.identifier }}'
    {%- endset -%}
    {{ return(run_query(q).columns[0].values()[0] > 0) }}
{%- endmacro %}

{% macro get_source_key_columns(keystore) -%}
    {%- if not umicore_utils.keystore_exists(keystore) -%}
        {{ return([]) }}
    {%- endif -%}
    {%- set v = run_query('select max(source_key_columns) from ' ~ keystore).columns[0].values()[0] -%}
    {{ return(v.split(',') if v else []) }}
{%- endmacro %}
