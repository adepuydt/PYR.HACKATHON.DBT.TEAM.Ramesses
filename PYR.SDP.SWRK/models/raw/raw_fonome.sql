{{ config(
    materialized='table',    
    post_hook="{{ warn_and_remove_duplicates(this) }}"
) }}

{{raw_parquet_extract('FONome',["externalCode","name_defaultValue","cust_capital","lastModifiedDateTime"])}}
