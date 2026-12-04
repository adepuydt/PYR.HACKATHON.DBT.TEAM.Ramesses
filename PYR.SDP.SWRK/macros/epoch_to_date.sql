{% macro epoch_to_date(column_name) %}
    cast(epoch_ms(cast(regexp_extract({{ column_name }}, '[0-9]+') as bigint)) as date)
{% endmacro %}
