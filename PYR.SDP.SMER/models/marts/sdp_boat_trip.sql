{{
    config(
        materialized='incremental'  , 
        unique_key='scd_id'
    )
}}

{% set src_query %}
select scd_id
  , Id as boat_trip_key
  , LedgerRef as ledger_ref
  , BoatId as boat_id
  , DivisionCode as division_code
  , DepartureHarbour as departure_harbour
  , ArrivalHarbour as arrival_harbour
  , QuarryId as quarry_id
  , MaterialCode as material_code
  , BlocksCarried as blocks_carried
  , DaysUnderWay as days
  , TripOn as trip_on
  , Deleted as is_deleted_ind
  , DateCreated as date_created
  , DateModified as date_modified
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_boat_trip") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["boat_trip_key"]  , 
    )
}}
