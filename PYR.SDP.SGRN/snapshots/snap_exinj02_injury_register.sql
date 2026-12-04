{% snapshot snap_exinj02_injury_register %}

{{
    config(
        unique_key='"Injury Id"',
        strategy='timestamp',
        updated_at='last_modified_ts',
        invalidate_hard_deletes=False
        )
}}

select *
  , current_timestamp as row_created_at
  , strptime("Last Modified", '%d/%m/%Y %H:%M') as last_modified_ts
from {{ ref('raw_exinj02_injury_register') }}

{% endsnapshot %}
