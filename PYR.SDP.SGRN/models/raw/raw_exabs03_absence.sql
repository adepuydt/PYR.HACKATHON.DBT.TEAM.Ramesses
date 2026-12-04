{{
    config(
        materialized = 'view'
    )
}}

{{ read_newest_csv_file(var('datalake_url'), 'EXABS03_Absence', min_modification_time='2026-09-01') }}
