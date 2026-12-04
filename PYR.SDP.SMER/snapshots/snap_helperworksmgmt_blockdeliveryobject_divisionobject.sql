{% snapshot snap_helperworksmgmt_blockdeliveryobject_divisionobject %}

{{
        config(
        unique_key="snap_helperworksmgmt_blockdeliveryobject_divisionobject_key",
        strategy='check',
        check_cols=['BlockDeliveryObjectId', 'DivisionCode'],
        invalidate_hard_deletes=True,
        post_hook="{{ umicore_utils.set_table_owner_in_dev(var('principal')) }}"
    )
}}

select *
  , current_timestamp as row_created_at
  , {{ dbt_utils.generate_surrogate_key(['BlockDeliveryObjectId', 'DivisionCode']) }} as snap_helperworksmgmt_blockdeliveryobject_divisionobject_key
from {{ ref('raw_helperworksmgmt_blockdeliveryobject_divisionobject') }}

{% endsnapshot %}
