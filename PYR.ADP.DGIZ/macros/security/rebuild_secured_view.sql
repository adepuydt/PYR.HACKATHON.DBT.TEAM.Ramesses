{% macro rebuild_secured_view(relation) %}
    {%- set current_user = env_var('GIZA_USER', 'W0002') -%}
    {%- set policies = run_query("select policy_type, column_name from security.policies where model = '" ~ relation.identifier ~ "' order by column_name") -%}
    {%- set masks = [] -%}
    {%- set row_filters = [] -%}
    {%- for p in policies.rows -%}
        {%- if p[0] == 'mask' -%}{%- do masks.append(p[1]) -%}{%- else -%}{%- do row_filters.append(p[1]) -%}{%- endif -%}
    {%- endfor -%}
    {%- do run_query("create or replace view " ~ relation.database ~ "." ~ relation.schema ~ "." ~ relation.identifier ~ "__secured as select * from " ~ relation) -%}
    {%- set sql -%}
        create or replace view {{ relation.database }}.{{ relation.schema }}.{{ relation.identifier }}__secured as
        select *{% if masks %} replace ({% for c in masks %}mask_filter({{ c }}) as {{ c }}{% if not loop.last %}, {% endif %}{% endfor %}){% endif %}
        from {{ relation }}
        {%- for c in row_filters %}
        {{ 'where' if loop.first else 'and' }} {{ c }} in (select division_code from {{ relation.database }}.gold.hlp_rls where user_name = '{{ current_user }}')
        {%- endfor %}
    {%- endset -%}
    {%- do run_query(sql) -%}
{% endmacro %}
