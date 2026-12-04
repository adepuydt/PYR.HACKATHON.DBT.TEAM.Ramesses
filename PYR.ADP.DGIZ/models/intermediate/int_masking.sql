{{
    config(
        materialized='table',
        post_hook="{{ create_mask_filter() }}"
    )
}}

select id
from {{ source('seed', 'masking_list') }}
