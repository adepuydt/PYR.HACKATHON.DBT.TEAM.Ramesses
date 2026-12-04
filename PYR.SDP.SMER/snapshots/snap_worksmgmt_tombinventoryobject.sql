{% snapshot snap_worksmgmt_tombinventoryobject %}

{{
    config(
        unique_key='Id',
        strategy='timestamp',
        updated_at ='DateModified::timestamp',
        invalidate_hard_deletes=False,
        post_hook="{{ umicore_utils.set_table_owner_in_dev(var('principal')) }}"
        )
}}

select *
  , current_timestamp as row_created_at
from {{ ref('raw_worksmgmt_tombinventoryobject') }}

{% endsnapshot %}
