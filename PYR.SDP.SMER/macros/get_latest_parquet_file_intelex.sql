{%- macro get_latest_parquet_file_intelex(volume_path) -%}

    {% set rank_value = var('rank', 1) %} -- Default rank is 1 if not provided

    {% set sql_statement %}
        with file_list as (
         select
        distinct filename as input_file_name,
        last_modified as file_modification_time
        from
        read_blob('{{ volume_path }}/*.parquet')
        ),
        ranked_files as (
        select
        input_file_name,
        row_number() over (order by file_modification_time desc, input_file_name desc) as rank
        from file_list)
        select input_file_name
        from ranked_files
        where rank = {{ rank_value }}
    {% endset %}

    {%- set latest_file = dbt_utils.get_single_value(sql_statement) -%}

    {% if execute %}
        {% do log("Loading parquet file: " ~ latest_file, info=True) %}
    {% endif %}

    {{ return(latest_file) }}

{%- endmacro -%}
