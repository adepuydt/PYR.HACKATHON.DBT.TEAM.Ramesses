{% snapshot snap_perperson %}

{{
    config(
        unique_key='personIdExternal',
        strategy='timestamp',
        updated_at='last_modified_ts',
        invalidate_hard_deletes=False
        )
}}

select *
  , current_timestamp as row_created_at
  , {{ epoch_to_timestamp('lastModifiedDateTime') }} as last_modified_ts
from {{ ref('raw_perperson') }}

{% endsnapshot %}
