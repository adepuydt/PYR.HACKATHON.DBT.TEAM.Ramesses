{% macro warn_and_remove_duplicates(model) %}
    {% set field_list = adapter.get_columns_in_relation(model) %}

    {% set duplicates_query %}
        select count(*) as duplicate_count
        from (
            select
                *,
                count(*) over (partition by
                    {% for field in field_list -%}
                        {{ field.name }}{% if not loop.last %}, {% endif %}
                    {% endfor %})
                as row_count
            from {{ model }}
        ) sub
        where row_count > 1
    {% endset %}

    {% if execute %}

        {% set result = run_query(duplicates_query) %}
        {% set duplicate_count = result.columns[0].values()[0] %}

        {% if duplicate_count > 0 %}
            {{ log("WARNING: Found " ~ duplicate_count ~ " duplicate rows in " ~ model ~ ". Removing duplicates...", info=True) }}
        {% else %}
            {{ log("INFO: No duplicate rows found in " ~ model, info=True) }}
        {% endif %}

        {% do run_query("create or replace temporary table dedup_tmp as select distinct * from " ~ model) %}
        {% do run_query("delete from " ~ model) %}
        {% do run_query("insert into " ~ model ~ " select * from dedup_tmp") %}

    {% endif %}
{% endmacro %}
