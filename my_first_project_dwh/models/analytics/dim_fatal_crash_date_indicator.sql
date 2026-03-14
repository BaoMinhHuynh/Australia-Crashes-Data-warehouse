WITH dim_christmas_period AS(
    SELECT
        TRUE AS christmas_period
    UNION ALL
    SELECT FALSE 
),
dim_easter_period AS(
    SELECT 
        TRUE AS easter_period
    UNION ALL
    SELECT FALSE 
),
dim_day_of_week AS(
    SELECT
        'Weekday' AS day_of_week
    UNION ALL
    SELECT 'Weekend'
    UNION ALL
    SELECT 'Undefined'        
),
dim_time_of_day AS(
    SELECT
        'Day' AS time_of_day
    UNION ALL
    SELECT 'Night'
    UNION ALL
    SELECT 'Undefined'        
)
SELECT 
    {{ dbt_utils.generate_surrogate_key([
        'dim_christmas_period.christmas_period',
        'dim_easter_period.easter_period',
        'dim_day_of_week.day_of_week',
        'dim_time_of_day.time_of_day'
    ]) }} AS fatal_crash_date_key,
    dim_christmas_period.christmas_period,
    dim_easter_period.easter_period,
    dim_day_of_week.day_of_week,
    dim_time_of_day.time_of_day
FROM dim_christmas_period
CROSS JOIN dim_easter_period
CROSS JOIN dim_day_of_week
CROSS JOIN dim_time_of_day
