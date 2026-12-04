{{
    config(
        materialized='view'
    )
}}

with deliveries as (
	select *
	from {{ ref('fct_block_delivery') }}
	qualify row_number() over (partition by record_no order by record_no) = 1
)

select f.division_code
	, sum(case when d.season = 'AKHET' then f.block_count end) AKHET
	, sum(case when d.season = 'PERET' then f.block_count end) Peret
	, sum(case when d.season = 'SHEMU' then f.block_count end) as shemu
from deliveries f
left join {{ ref('dim_days') }} d on d.sk_dim_days = f.sk_dim_days
group by f.division_code
