{{
    config(
        materialized='table'
    )
}}

with job as (
    select *
    from {{ ref('raw_sdp_job') }}
    where row_valid_to is null
    qualify row_number() over (partition by user_code order by job_seq_num desc) = 1
)

select p.person_code  as worker_code   
  , p.name as worker_name
  , p.father_name
  , job.division_code 
  , d.gang_code
  , d.gang_name
  , d.phyle_name
  , job.job_code
  , job.employee_status_code
  , job.employment_type
  , job.employee_skill_level
  , job.employee_manager_id
  , job.job_start_date
  , job.job_end_date
  , greatest(p.row_valid_from, job.row_valid_from) as row_valid_from
  , cast(null as timestamp) as row_valid_to
  , greatest(p.row_updated_at, job.row_updated_at) as row_updated_at
from {{ ref('raw_sdp_person') }} as p
left join job on job.user_code = p.person_code
left join {{ ref('raw_sdp_division') }} d on d.division_code = job.division_code and d.row_valid_to is null
where p.row_valid_to is null
  and p.person_code != ''
