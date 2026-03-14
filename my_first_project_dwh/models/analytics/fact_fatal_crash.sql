WITH fact_fatal_crash__source AS(
    SELECT *
    FROM `min-dwh-dataset.fatal_crashes_australia.bitre_fatal_crash`
),
    fact_fatal_crash__rename AS (
        SELECT 
            `Crash ID` AS crash_key,
            `Number Fatalities` AS number_fatalities,
            `Speed Limit` AS speed_limit,
            `Month` AS month,
            `Year` AS year,
            `State` AS state,
            `Dayweek` AS day_week,
            `Crash Type` AS crash_type,
            `Bus Involvement` AS bus_involvement,
            `Heavy Rigid Truck Involvement` AS heavy_rigid_truck_involvement,
            `Articulated Truck Involvement` AS articulated_truck_involvement,
            `National Remoteness Areas` AS nation_remoteness_areas, 
            `SA4 Name 2021` AS sa4_name_2021,
            `National LGA Name 2021` AS national_lga_name_2021_raw,
            `National Road Type` AS national_road_type,
            `Christmas Period` AS christmas_period,
            `Easter Period` AS easter_period,
            `Day of week` AS day_of_week_raw,
            `Time` AS crash_time,
            `Time of day` AS time_of_day_raw
        FROM fact_fatal_crash__source
    ),
    fact_fatal_crash__clean_to_cast AS(
        SELECT * ,
        CASE 
            WHEN national_lga_name_2021_raw IS NULL OR national_lga_name_2021_raw = 'Unknown'  THEN 'Undefined'
            WHEN national_lga_name_2021_raw = 'Unincorporated' THEN 'Unincorporated NSW'
            WHEN national_lga_name_2021_raw = 'Central Coast' THEN 'Central Coast (NSW)'
            WHEN national_lga_name_2021_raw = 'Nambucca' THEN 'Nambucca Valley'
            WHEN national_lga_name_2021_raw = 'Campbelltown' THEN 'Campbelltown (NSW)'
            WHEN national_lga_name_2021_raw = 'Bayside' THEN 'Bayside (NSW)'
            ELSE national_lga_name_2021_raw
        END AS national_lga_name_2021,
        CASE 
            WHEN time_of_day_raw = 'Unknown' THEN 'Undefined'
            ELSE time_of_day_raw
        END AS time_of_day,
        CASE 
            WHEN day_of_week_raw = 'Unknown' THEN 'Undefined'
            ELSE day_of_week_raw
        END AS day_of_week,
        CASE
            WHEN bus_involvement = 'Yes' THEN TRUE 
            WHEN bus_involvement = 'No' THEN FALSE 
            ELSE NULL
        END AS is_bus_involvement,
        CASE
            WHEN heavy_rigid_truck_involvement = 'Yes' THEN TRUE 
            WHEN heavy_rigid_truck_involvement = 'No' THEN FALSE 
            ELSE NULL
        END AS is_heavy_rigid_truck_involvement,
        CASE
            WHEN articulated_truck_involvement = 'Yes' THEN TRUE 
            WHEN articulated_truck_involvement = 'No' THEN FALSE 
            ELSE NULL
        END AS is_articulated_truck_involvement,
        PARSE_DATE('%Y-%m-%d', FORMAT('%04d-%02d-01', year, month)) AS year_month,
         CASE 
          WHEN speed_limit = '<40' THEN 40
          WHEN SAFE_CAST(speed_limit AS INTEGER) IS NOT NULL THEN CAST(speed_limit AS INTEGER)
          ELSE NULL
         END AS speed_limit_cleaned
        FROM fact_fatal_crash__rename
    ),
    fact_fatal_crash__cast_type AS (
        SELECT 
            CAST(year_month AS DATE) AS year_month,
            CAST(crash_key AS INTEGER) AS crash_key,
            CAST(crash_type AS STRING) AS crash_type,
            CAST(number_fatalities AS INTEGER) AS number_fatalities,
            CAST(speed_limit_cleaned AS INTEGER) AS speed_limit,
            CAST(state AS STRING) AS state,
            CAST(is_bus_involvement AS BOOLEAN) AS is_bus_involvement_boolean,
            CAST(is_heavy_rigid_truck_involvement AS BOOLEAN) AS is_heavy_rigid_truck_involvement_boolean,
            CAST(is_articulated_truck_involvement AS BOOLEAN) AS is_articulated_truck_involvement_boolean,
            CAST(national_lga_name_2021 AS STRING) AS national_lga_name_2021,
            CAST(easter_period AS BOOLEAN) AS easter_period,
            CAST(christmas_period AS BOOLEAN) AS christmas_period,
            CAST(day_of_week AS STRING) AS day_of_week,
            SAFE.PARSE_TIME('%H:%M', crash_time) crash_time,
            CAST(time_of_day AS STRING) AS time_of_day
        FROM fact_fatal_crash__clean_to_cast
    ),
    fact_fatal_crash__covert_boolean AS (
        SELECT *,
            CASE 
                WHEN is_bus_involvement_boolean IS TRUE THEN 'Bus Involvemented'
                WHEN is_bus_involvement_boolean IS FALSE THEN 'Not Bus Involvemented'
                WHEN is_bus_involvement_boolean IS NULL THEN 'Undefined'
                ELSE 'Invalid' 
            END AS is_bus_involvement,
            CASE 
                WHEN is_heavy_rigid_truck_involvement_boolean IS TRUE THEN 'Heavy Rigid Truck Involvemented'
                WHEN is_heavy_rigid_truck_involvement_boolean IS FALSE THEN 'Not Heavy Rigid Truck Involvemented'
                WHEN is_heavy_rigid_truck_involvement_boolean IS NULL THEN 'Undefined'
                ELSE 'Invalid' 
            END AS is_heavy_rigid_truck_involvement,
            CASE 
                WHEN is_articulated_truck_involvement_boolean IS TRUE THEN 'Articulated Truck Involvemented'
                WHEN is_articulated_truck_involvement_boolean IS FALSE THEN 'Not Articulated Truck Involvemented'
                WHEN is_articulated_truck_involvement_boolean IS NULL THEN 'Undefined'
                ELSE 'Invalid' 
            END AS is_articulated_truck_involvement,
        FROM fact_fatal_crash__cast_type
    )
SELECT 
    fact_fatal_crash.crash_key,
    {{ dbt_utils.generate_surrogate_key([
        'fact_fatal_crash.crash_type',
        'fact_fatal_crash.is_bus_involvement',
        'fact_fatal_crash.is_heavy_rigid_truck_involvement',
        'fact_fatal_crash.is_articulated_truck_involvement'
    ]) }} AS fatal_crash_vihicle_key,
    {{ dbt_utils.generate_surrogate_key([
        'fact_fatal_crash.christmas_period',
        'fact_fatal_crash.easter_period',
        'fact_fatal_crash.day_of_week',
        'fact_fatal_crash.time_of_day'
    ]) }} AS fatal_crash_date_key,
    {{ dbt_utils.generate_surrogate_key([
        'fact_fatal_crash.crash_key', 
        'fact_fatal_crash.state'
    ]) }} AS location_key,
    fact_fatal_crash.number_fatalities,
    fact_fatal_crash.year_month,
    fact_fatal_crash.crash_time,
    fact_fatal_crash.speed_limit,
    fact_population_dwelling.population,
    fact_population_dwelling.dwelling_record,
    fact_fatal_crash.national_lga_name_2021
FROM fact_fatal_crash__covert_boolean AS fact_fatal_crash
LEFT JOIN {{ ref('stg_fact_population_dwelling') }}  AS fact_population_dwelling
ON fact_fatal_crash.national_lga_name_2021 = fact_population_dwelling.lga_new 