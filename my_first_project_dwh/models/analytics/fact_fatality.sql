WITH fact_fatal_crash__source_clean AS(
    SELECT *
    FROM {{ ref('stg_fact_fatality_clean') }}
)
SELECT 
    crash_key,
    {{ dbt_utils.generate_surrogate_key(['fatality_key', 'road_user']) }} AS fatal_crash_person_key,
    fatality_key,
    speed_limit,
    year_month,
FROM fact_fatal_crash__source_clean