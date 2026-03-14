WITH dim_is_bus_involvement AS (
    SELECT 
        TRUE AS is_bus_involvement_boolean,
        "Bus Involvemented" AS is_bus_involvement
    UNION ALL 
    SELECT
        FALSE AS is_bus_involvement_boolean,
        "Not Bus Involvemented" AS is_bus_involvement
    UNION ALL
    SELECT
        NULL AS is_bus_involvement_boolean,
        "Undefined" AS is_bus_involvement
),
dim_is_heavy_rigid_truck_involvement AS (
    SELECT 
        TRUE AS is_heavy_rigid_truck_involvement_boolean,
        "Heavy Rigid Truck Involvemented" AS is_heavy_rigid_truck_involvement
    UNION ALL 
    SELECT
        FALSE AS is_heavy_rigid_truck_involvement_boolean,
        "Not Heavy Rigid Truck Involvemented" AS is_heavy_rigid_truck_involvement
    UNION ALL
    SELECT
        NULL AS is_heavy_rigid_truck_involvement_boolean,
        "Undefined" AS is_heavy_rigid_truck_involvement
),
dim_is_articulated_truck_involvement AS(
    SELECT 
        TRUE AS is_articulated_truck_involvement_boolean,
        "Articulated Truck Involvemented" AS is_articulated_truck_involvement
    UNION ALL 
    SELECT
        FALSE AS is_articulated_truck_involvement_boolean,
        "Not Articulated Truck Involvemented" AS is_articulated_truck_involvement
    UNION ALL
    SELECT
        NULL AS is_articulated_truck_involvement_boolean,
        "Undefined" AS is_articulated_truck_involvement
),
dim_crash_type AS (
    SELECT 
        'Single' AS crash_type 
    UNION ALL
        SELECT 'Multiple'
)
SELECT 
   {{ dbt_utils.generate_surrogate_key([
        'dim_crash_type.crash_type',
        'dim_is_bus_involvement.is_bus_involvement',
        'dim_is_heavy_rigid_truck_involvement.is_heavy_rigid_truck_involvement',
        'dim_is_articulated_truck_involvement.is_articulated_truck_involvement'
    ]) }} AS fatal_crash_vihicle_key,
    dim_crash_type.crash_type,
    dim_is_bus_involvement.is_bus_involvement_boolean,
    dim_is_bus_involvement.is_bus_involvement,
    dim_is_heavy_rigid_truck_involvement.is_heavy_rigid_truck_involvement_boolean,
    dim_is_heavy_rigid_truck_involvement.is_heavy_rigid_truck_involvement,
    dim_is_articulated_truck_involvement.is_articulated_truck_involvement_boolean,
    dim_is_articulated_truck_involvement.is_articulated_truck_involvement
FROM dim_crash_type
CROSS JOIN dim_is_bus_involvement
CROSS JOIN dim_is_heavy_rigid_truck_involvement
CROSS JOIN dim_is_articulated_truck_involvement
