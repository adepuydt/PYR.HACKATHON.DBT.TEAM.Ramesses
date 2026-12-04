{{ config(
    materialized='table',    
    post_hook="{{ warn_and_remove_duplicates(this) }}"
) }}

{{raw_parquet_extract('FODivision',["externalCode","name_defaultValue","cust_phyle","cust_gangCode","cust_gangName","cust_crew","lastModifiedDateTime"])}}
