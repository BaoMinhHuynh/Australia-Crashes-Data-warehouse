WITH fact_fatality__source AS(
    SELECT *
    FROM `min-dwh-dataset.fatal_crashes_australia.bitre_fatality`
),
    fact_fatality__rename AS (
        SELECT 
            `Crash ID` AS crash_key,
            `Speed Limit` AS speed_limit,
            `Month` AS month,
            `Year` AS year,
            `State` AS state,
            `Dayweek` AS day_week,
            `Crash Type` AS crash_type,
            `Road User` AS road_user_raw,
            `Gender` AS gender_raw,
            `Age` AS age,
            `Age Group` AS age_group_raw,
            `Bus Involvement` AS bus_involvement,
            `Heavy Rigid Truck Involvement` AS heavy_rigid_truck_involvement,
            `Articulated Truck Involvement` AS articulated_truck_involvement,
            `National Remoteness Areas` AS nation_remoteness_areas, 
            `SA4 Name 2021` AS sa4_name_2021,
            `National LGA Name 2021` AS national_lga_name_2021,
            `National Road Type` AS national_road_type,
            `Christmas Period` AS christmas_period,
            `Easter Period` AS easter_period,
            `Day of week` AS day_of_week,
        FROM fact_fatality__source
    ),
    fact_fatality__clean_to_cast AS(
      SELECT * ,
        CASE
            WHEN road_user_raw IN ('Other/-9','Unknown') THEN 'Undefined'
            ELSE road_user_raw
        END AS road_user,
        CASE
            WHEN gender_raw = '-9' THEN 'Undefined'
            ELSE gender_raw
        END AS gender,
        CASE 
            WHEN age_group_raw = '-9' THEN 'Undefined'
            ELSE age_group_raw
        END AS age_group,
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
      FROM fact_fatality__rename
    ),
    fact_fatality_crash__cast_type AS (
        SELECT 
            CAST(year_month AS DATE) AS year_month,
            CAST(crash_key AS INTEGER) AS crash_key,
            CAST(speed_limit_cleaned AS INTEGER) AS speed_limit,
            CAST(is_bus_involvement AS BOOLEAN) AS is_bus_involvement_boolean,
            CAST(is_heavy_rigid_truck_involvement AS BOOLEAN) AS is_heavy_rigid_truck_involvement_boolean,
            CAST(is_articulated_truck_involvement AS BOOLEAN) AS is_articulated_truck_involvement_boolean,
            CAST(road_user AS STRING) AS road_user,
            CAST(gender AS STRING) AS gender,
            CAST(age AS INTEGER) AS age,
            CAST(age_group AS STRING) AS age_group
        FROM fact_fatality__clean_to_cast
    ),
    fact_fatality_crash__covert_boolean AS (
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
        FROM fact_fatality_crash__cast_type
    )
SELECT 
    crash_key,
    CONCAT(crash_key, '-PE-',CAST(ROW_NUMBER() OVER (PARTITION BY crash_key ORDER BY age, gender) AS STRING)
  ) AS fatality_key,  
    year_month,
    speed_limit,
    is_bus_involvement,
    is_heavy_rigid_truck_involvement,
    is_articulated_truck_involvement,
    road_user,
    gender,
    age,
    age_group
FROM fact_fatality_crash__covert_boolean