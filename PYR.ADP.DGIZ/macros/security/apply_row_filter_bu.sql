{#
    Sets the row filter on division. Databricks: ALTER TABLE ... SET ROW FILTER row_filter_bu ON (division_code).
    Locally the policy is registered in security.policies and applied in the view <model>__secured.
#}
{% macro apply_row_filter_bu(model) %}
    {%- if execute -%}
        {%- do run_query("delete from security.policies where model = '" ~ model.identifier ~ "' and policy_type = 'row'") -%}
        {%- do run_query("insert into security.policies values ('" ~ model.identifier ~ "', 'row', 'division_code', current_timestamp)") -%}
        {%- do rebuild_secured_view(model) -%}
    {%- endif -%}
{% endmacro %}
