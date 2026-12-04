 {%- macro get_latest_parquet_file(volume_path) -%}

    {% set rank_value = var('rank', 1) %} -- Default rank is 1 if not provided

    {% set sql_statement %}
        with file_list as (
        select distinct
            filename as input_file_name,
            string_split(replace(filename, '\\', '/'), '/')[-1] as file_name
        from read_parquet('{{ volume_path }}/*.parquet', filename = true)
        ),
        extracted_timestamps as (
        select
            input_file_name,
            file_name,
            -- Extract the last part of the file name before the file extension
            string_split(string_split(file_name, '_')[-1], '.')[1] as timestamp_raw,
            -- Convert the timestamp_raw to a proper TIMESTAMP
            try_strptime(string_split(string_split(file_name, '_')[-1], '.')[1], '%Y%m%d%H%M') as timestamp_col
        from file_list
        ),
        ranked_files as (
        select
            input_file_name,
            timestamp_raw,
            timestamp_col,
            row_number() over (order by timestamp_col desc) as rank
        from extracted_timestamps)

        select input_file_name
        from ranked_files
        where rank = {{ rank_value }}
    {% endset %}

    {%- set latest_file = dbt_utils.get_single_value(sql_statement) -%}

    {{ return(latest_file) }}

{%- endmacro -%}
