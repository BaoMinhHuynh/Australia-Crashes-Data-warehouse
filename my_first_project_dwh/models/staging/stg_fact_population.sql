WITH stg_fact_population__source AS (
    SELECT *
    FROM `min-dwh-dataset.fatal_crashes_australia.population_estimate_by_lag`
),
    stg_fact_population__rename AS (
        SELECT 
            `LGA code` AS lga_code,
            `Local Government Area` AS lga,
            `Year` AS year,
            `Population` AS population
        FROM stg_fact_population__source
    ),
    stg_fact_population__cast AS (
        SELECT
            CAST(lga_code AS INTEGER) AS lga_code,
            CAST(lga AS STRING) AS lga,
            CAST(year AS INTEGER) AS year,
            CAST(population AS INTEGER) AS population
        FROM stg_fact_population__rename
    ),
     stg_fact_population__standard_name AS(
        SELECT *,
            CASE 
                WHEN lga = 'Anangu Pitjantjatjara Yankunytjatjara' THEN 'Anangu Pitjantjatjara Yunkunytjatjara'
                WHEN lga = 'Break O`Day'  THEN "Break O'Day"
                WHEN lga = 'Snowy Monaro' THEN 'Snowy Monaro Regional'
                WHEN lga = 'Mid-Western' THEN 'Mid-Western Regional'
                WHEN lga = 'Armidale' THEN 'Armidale Regional'
                WHEN lga = 'Bathurst' THEN 'Bathurst Regional'
                WHEN lga = 'Tamworth' THEN 'Tamworth Regional'
                WHEN lga = 'Dubbo' THEN 'Dubbo Regional'
                WHEN lga = 'Queanbeyan-Palerang' THEN 'Queanbeyan-Palerang Regional'
                ELSE lga
            END AS lga_new
        FROM stg_fact_population__cast
    )
SELECT 
    lga_code,
    lga_new,
    year,
    population
FROM stg_fact_population__standard_name