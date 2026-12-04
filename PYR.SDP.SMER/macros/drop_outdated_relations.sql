{#
    Drops the tables and views in bronze, silver and gold that are no longer produced by a model.
    Usage: dbt run-operation drop_outdated_relations
#}
{% macro drop_outdated_relations(dry_run=False) %}
    {%- set current_models = [] -%}
    {%- for node in graph.nodes.values() | selectattr("resource_type", "equalto", "model") -%}
        {%- do current_models.append(node.alias | lower) -%}
    {%- endfor -%}

    {%- for schema_name in ['bronze', 'silver', 'gold'] -%}
        {%- set q -%}
            select table_name, table_type
            from information_schema.tables
            where table_catalog = '{{ target.database }}' and table_schema = '{{ schema_name }}'
        {%- endset -%}
        {%- for row in run_query(q).rows -%}
            {%- if row[0] | lower not in current_models -%}
                {%- set kind = 'view' if row[1] == 'VIEW' else 'table' -%}
                {%- set drop_sql = 'drop ' ~ kind ~ ' if exists ' ~ target.database ~ '.' ~ schema_name ~ '.' ~ row[0] -%}
                {%- if dry_run -%}
                    {{ log('would run: ' ~ drop_sql, info=true) }}
                {%- else -%}
                    {%- do run_query(drop_sql) -%}
                    {{ log('dropped ' ~ schema_name ~ '.' ~ row[0], info=true) }}
                {%- endif -%}
            {%- endif -%}
        {%- endfor -%}
    {%- endfor -%}
{% endmacro %}
