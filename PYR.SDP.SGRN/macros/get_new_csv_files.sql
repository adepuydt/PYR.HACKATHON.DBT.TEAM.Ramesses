{%- macro get_new_csv_files(volume_path, base_file_name, min_modification_time) -%}
{% if execute %}
{% set latest_file_sql %}
    select filename as file_path
    from read_blob('{{ volume_path }}/{{ base_file_name }}/*.csv')
    {% if min_modification_time is not none %}
    where last_modified >= CAST('{{ min_modification_time }}' AS TIMESTAMP)
    {% endif %}
    order by last_modified desc, filename desc
    limit 1
{% endset %}

{% set results = run_query(latest_file_sql) %}
{% if results is none or results | length == 0 %}
    {{ exceptions.raise_compiler_error("No CSV file found for " ~ base_file_name ~ " newer than " ~ min_modification_time) }}
{% endif %}
{% set file_path = results.columns['file_path'].values()[0] %}
{{ return([file_path]) }}
{% else %}
{{ return([volume_path ~ '/' ~ base_file_name ~ '/*.csv']) }}
{% endif %}

{%- endmacro -%}

{%- macro read_newest_csv_file(volume_path, base_file_name, min_modification_time) -%}
{% set volume_path = volume_path or var('sahr_landing_path', '/Volumes/hr_sdp_sahr_prd/landingzone/exadp02') %}
{% set new_files = get_new_csv_files(volume_path, base_file_name, min_modification_time) %}
{% set file_path = new_files[0] %}
select *
    , filename as source_file_path
from read_csv('{{ file_path }}'
    , header = true
    , all_varchar = true
    , filename = true
)
{%- endmacro -%}
