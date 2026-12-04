{% macro epoch_to_timestamp(column_name) %}
    epoch_ms(cast(regexp_extract({{ column_name }}, '[0-9]+') as bigint))
{% endmacro %}
