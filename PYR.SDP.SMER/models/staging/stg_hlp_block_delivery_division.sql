{{
    config(
        materialized='incremental',
        unique_key='scd_id'
    )
}}
with src as (
    select RecordId as hlp_block_delivery_division_key
      , BlockDeliveryObjectId as block_delivery_key
      , DivisionCode as division_code
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_helperworksmgmt_blockdeliveryobject_divisionobject') }}
    )
select *
, {{ dbt_utils.generate_surrogate_key(['hlp_block_delivery_division_key', 'row_updated_at']) }} as scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
