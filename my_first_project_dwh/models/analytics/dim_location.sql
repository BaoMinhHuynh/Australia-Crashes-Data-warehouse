WITH dim_location__source AS(
    SELECT *
    FROM `min-dwh-dataset.fatal_crashes_australia.bitre_fatal_crash`
),
    dim_location__rename AS(
        SELECT
             `Crash ID` AS crash_key,
             `State` AS state,
             `National Remoteness Areas` AS nation_remoteness_areas, 
             `SA4 Name 2021` AS sa4_name_2021,
             `National LGA Name 2021` AS national_lga_name_2021,
             `National Road Type` AS national_road_type,
        FROM dim_location__source
    ),
    dim_location__cast AS(
        SELECT 
            CAST(crash_key AS INTEGER) AS crash_key,
            CAST(state AS STRING) AS state,
            CAST(sa4_name_2021 AS STRING) AS sa4_name_2021,
            CAST(national_lga_name_2021 AS STRING) AS national_lga_name_2021,
            CAST(nation_remoteness_areas AS STRING) AS nation_remoteness_areas,
            CAST(national_road_type AS STRING) AS national_road_type
        FROM dim_location__rename
    )
SELECT 
    {{ dbt_utils.generate_surrogate_key(['crash_key', 'state']) }} AS location_key,
    state,
    nation_remoteness_areas,
    national_lga_name_2021,
    sa4_name_2021,
    national_road_type
FROM dim_location__cast
