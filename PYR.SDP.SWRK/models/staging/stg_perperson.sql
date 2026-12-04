{{
    config(
        materialized='incremental',
        unique_key='person_scd_id'
    )
}}
with src as (
    select personIdExternal as person_code
      , firstName as name
      , fatherName as father_name
      , birthYearBc as birth_year_bc
      , homeNome as home_nome_code -- path code of the nome, see sdp_nome
      , {{ umicore_utils.get_audit_columns(is_built_on_source_snapshot=true) }}
    from {{ ref('snap_perperson') }}
)
select *
, {{ dbt_utils.generate_surrogate_key(['person_code', 'row_updated_at']) }} as person_scd_id
from src
where {{ umicore_utils.get_default_incremental_predicate() }}
