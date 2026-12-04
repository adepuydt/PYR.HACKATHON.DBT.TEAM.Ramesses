{{ config(
    materialized='table',    
    post_hook="{{ warn_and_remove_duplicates(this) }}"
) }}

{{raw_parquet_extract('PerPerson',["personIdExternal","firstName","fatherName","birthYearBc","homeNome","lastModifiedDateTime"])}}
