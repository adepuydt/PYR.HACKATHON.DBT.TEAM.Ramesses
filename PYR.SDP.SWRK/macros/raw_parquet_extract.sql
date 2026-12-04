{% macro raw_parquet_extract(tablename, fieldlist = '*') -%}

    {% set load_type = var('api_load_type') %}

    {% if load_type == 'full' %}
        {% set landingzone_folder = var('landingzone_path') + '/success_factors/FullLoad/' + tablename %}
    {% elif load_type == 'incremental' %}
        {% set landingzone_folder = var('landingzone_path') + '/success_factors/' + tablename %}
    {% else %}
        {% set landingzone_folder = var('landingzone_path') + '/success_factors/FullLoad/' + tablename %}
    {% endif %}

    {% set volume_path = get_latest_parquet_file(landingzone_folder) %}

    select
        {% if fieldlist != '*'%}
            {%- for field in fieldlist -%}
                {{field}}
                {%- if not loop.last -%}
                    ,
                {% endif -%}
            {%- endfor -%}
        {%- else -%}
            *
        {%- endif %}
        ,filename as from_file
        --Retrieve run time from file name
        ,try_strptime(string_split(string_split(replace(filename, '\\', '/'), '_')[-1], '.')[1], '%Y%m%d%H%M') as from_file_timestamp
    from read_parquet('{{volume_path}}', filename = true)

{%- endmacro %}
