WITH dim_crash_person__source AS (
    SELECT *
    FROM `min-dwh-dataset.dbt_analytics_staging.stg_fact_fatality_clean`
)
SELECT 
   {{ dbt_utils.generate_surrogate_key(['fatality_key', 'road_user']) }} AS fatal_crash_person_key,
   road_user,
   gender,
   age,
   age_group
FROM dim_crash_person__source


