{% macro clean_location_name(column_name) %}
    trim(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(
        {{ column_name }},
        '&amp;', '&'), '&apos;', ''''), '&quot;', '"'), '&lt;', '<'), '&gt;', '>'), '&nbsp;', ' '),
        'é', 'e'), 'è', 'e'), 'ê', 'e'), 'à', 'a'), 'â', 'a'), 'ô', 'o'), 'î', 'i'), 'û', 'u'), 'ç', 'c'),
        '  ', ' '), chr(9), ' '), chr(10), ' '), chr(13), ' '), '\', '/'))
{% endmacro %}
