{{
    config(
        materialized='table'
    )
}}

SELECT l.location_code AS pyramid_code
    , l.location_name pyramid_name
    , l.planned_courses AS PlannedCourses
    , max(f.placed_course) AS top_course_placed
    , SUM(f.block_count) AS blocks_delivered
    , round(100.0 * try_cast(max(f.placed_course) AS int) / try_cast(l.planned_courses AS int), 1) as pct_courses_complete
FROM {{ ref('fct_block_delivery') }} f
JOIN {{ ref('dim_location') }} l ON l.location_key = f.pyramid_location_key
group by l.location_code, l.location_name, l.planned_courses
