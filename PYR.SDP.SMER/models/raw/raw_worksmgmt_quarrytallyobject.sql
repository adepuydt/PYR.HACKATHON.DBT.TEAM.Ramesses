{{
  config(
    materialized = 'view'
    )
}}

 
{% set volume_path = get_latest_parquet_file_intelex(var('volume_path_works_api') + 'WorksMgmt_QuarryTallyObject') %}

select distinct Id
, QuarryId
, DivisionCode
, TallyOn
, BlocksCut
, BlocksBroken
, Deleted
, DateCreated
, DateModified
from read_parquet('{{ volume_path }}')
