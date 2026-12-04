{#
    Sets the mask on a column. Databricks: ALTER TABLE ... ALTER COLUMN ... SET MASK mask_filter.
    Locally the policy is registered in security.policies and applied in the view <model>__secured.
#}
{% macro apply_mask_filter(column_name) %}
    {%- if execute -%}
        {%- do run_query("delete from security.policies where model = '" ~ this.identifier ~ "' and policy_type = 'mask' and column_name = '" ~ column_name ~ "'") -%}
        {%- do run_query("insert into security.policies values ('" ~ this.identifier ~ "', 'mask', '" ~ column_name ~ "', current_timestamp)") -%}
        {%- do rebuild_secured_view(this) -%}
    {%- endif -%}
{% endmacro %}
