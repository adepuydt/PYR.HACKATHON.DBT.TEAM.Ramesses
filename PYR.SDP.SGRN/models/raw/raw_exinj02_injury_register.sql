{{
    config(
        materialized = 'view'
    )
}}

{{ read_newest_csv_file(var('datalake_url'), 'EXINJ02_Injury_Register', min_modification_time='2026-09-01') }}
