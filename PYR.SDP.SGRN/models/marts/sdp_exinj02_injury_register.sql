{{
    config(
        materialized='incremental'  , 
        unique_key='injury_scd_id'
    )
}}

{% set src_query %}
select injury_scd_id
  , injury_key
  , version
  , worker_code
  , physician_code
  , injury_type_code
  , body_part
  , cause
  , location_code
  , injured_on
  , treatment
  , days_lost
  , outcome
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_exinj02_injury_register") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["injury_key"]  , 
    )
}}
