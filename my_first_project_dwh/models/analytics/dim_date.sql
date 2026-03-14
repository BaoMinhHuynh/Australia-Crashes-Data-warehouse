WITH dim_date__generate AS(
    SELECT
    *
  FROM
    UNNEST(GENERATE_DATE_ARRAY('1989-01-01', '2030-12-31', INTERVAL 1 DAY)) AS date
), date_cast AS(
  SELECT date
  FROM dim_date__generate
)
SELECT
  FORMAT_DATE('%F', date)  AS date,
  FORMAT_DATE('%A', date) AS day_of_week,
  FORMAT_DATE('%a', date) AS day_of_week_short,
  (CASE WHEN FORMAT_DATE('%A', date) IN ('Sunday', 'Saturday') THEN 'Weekend' ELSE 'Week Day' END) AS is_weekday_or_weekend,
  DATE_TRUNC(date, MONTH) AS year_month,
  EXTRACT(MONTH FROM date) AS month,
  DATE_TRUNC(date, YEAR) AS year,
   EXTRACT(YEAR FROM date) AS year_number,
FROM dim_date__generate