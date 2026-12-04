{{
  config(
    materialized = 'view'
    )
}}

 
{% set volume_path = get_latest_parquet_file_intelex(var('volume_path_works_api') + 'HelperWorksMgmt_BlockDeliveryObject_DivisionObject') %}

select *
from read_parquet('{{ volume_path }}')
