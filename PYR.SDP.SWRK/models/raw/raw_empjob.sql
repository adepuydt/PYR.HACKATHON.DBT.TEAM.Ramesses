{{ config(
    materialized='table',    
    post_hook="{{ warn_and_remove_duplicates(this) }}"
) }}

{{raw_parquet_extract('EmpJob',["userId","startDate","endDate","seqNumber","division","managerId","jobCode","emplStatus","employmentType","customString13","lastModifiedDateTime"])}}
