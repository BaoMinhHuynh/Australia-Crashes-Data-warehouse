WITH stg_fact_population_dwelling__source AS (
    SELECT   *
    FROM `min-dwh-dataset.fatal_crashes_australia.dwelling_count_by_lag` 
),
    stg_fact_population_dwelling__rename AS (
        SELECT 
            `LGA ` AS lga,
            `Dwelling Records` AS dwelling_record
        FROM stg_fact_population_dwelling__source
    ),
    stg_fact_population_dwelling__cast AS (
        SELECT
            CAST(lga AS STRING) AS lga,
            CAST(dwelling_record AS INTEGER) AS dwelling_record
        FROM stg_fact_population_dwelling__rename
    ),
    stg_fact_population_dwelling__standard_name AS(
        SELECT *,
            CASE 
                WHEN lga = 'Upper Lachlan Shire' THEN 'Upper Lachlan'
                WHEN lga = 'Warrumbungle Shire' THEN 'Warrumbungle'
                WHEN lga = 'Greater Hume Shire' THEN 'Greater Hume'
                WHEN lga = 'Upper Hunter Shire' THEN 'Upper Hunter'
                WHEN lga = 'The Hills Shire' THEN 'The Hills'
                WHEN lga = 'Sutherland Shire' THEN 'Sutherland'
                WHEN lga = 'Cootamundra-Gundagai Regional' THEN 'Cootamundra-Gundagai'
                ELSE lga
            END AS lga_new
        FROM stg_fact_population_dwelling__cast
    )
SELECT 
    COALESCE(fact_population_dwelling.lga_new, fact_population.lga_new) AS lga_new,
    fact_population_dwelling.dwelling_record,
    fact_population.population
FROM stg_fact_population_dwelling__standard_name AS fact_population_dwelling
FULL OUTER JOIN {{ ref('stg_fact_population') }} AS fact_population
ON fact_population_dwelling.lga_new = fact_population.lga_new
WHERE fact_population.year = 2023 OR fact_population.population IS NULL OR fact_population.lga_new IS NULL