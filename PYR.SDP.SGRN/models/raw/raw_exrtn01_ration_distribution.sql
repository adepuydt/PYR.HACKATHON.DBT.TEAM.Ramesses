{{
    config(
        materialized = 'view'
    )
}}

with src as (
{{ read_newest_csv_file(var('datalake_url'), 'EXRTN01_Ration_Distribution', min_modification_time='2026-09-01') }}
)
select * replace (replace("Quantity", ',', '.') as "Quantity")
from src
