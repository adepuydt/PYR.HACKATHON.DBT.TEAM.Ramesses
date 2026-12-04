{{
    config(
        materialized='table'
    )
}}

select code as absence_reason_code
  , name
  , is_paid
from {{ ref('absence_reason') }}
