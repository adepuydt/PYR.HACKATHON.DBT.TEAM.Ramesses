{{
    config(
        materialized='incremental'  , 
        unique_key='person_scd_id'
    )
}}

{% set src_query %}
select person_scd_id
  , person_code
  , name
  , father_name
  , birth_year_bc
  , home_nome_code -- path code of the nome, see sdp_nome
  , {{ umicore_utils.get_audit_columns() }}
from {{ ref("stg_perperson") }}
where {{ umicore_utils.get_default_incremental_predicate() }}
{% endset %}

{{
    umicore_utils.sdp(
        src_query=src_query  , 
        delete_timestamp_required=true  , 
        pk_cols=["person_code"]  , 
    )
}}
