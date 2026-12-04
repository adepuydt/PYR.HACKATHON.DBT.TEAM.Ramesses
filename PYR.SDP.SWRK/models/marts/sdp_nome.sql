{{
    config(
        materialized='incremental'  , 
        unique_key='nome_scd_id'
    )
}}

{% set src_query %}
select nome_scd_id
  , externalCode as nome_path
  , name_defaultValue as nome_name
  , cust_capital as capital
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_fonome") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["nome_path"]  , 
    )
}}
