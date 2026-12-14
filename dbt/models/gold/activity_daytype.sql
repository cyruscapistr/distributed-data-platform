{{ config(materialized='table') }}

SELECT
  actcode_code,
  actcode_text,
  weekday_avg,
  weekend_avg
FROM (
  SELECT actcode_code, actcode_text, period_type, avg_hrs_per_day
  FROM {{ ref('time_spent') }}
  WHERE period_type IN ('weekday', 'weekend')
)
PIVOT (
  AVG(avg_hrs_per_day)
  FOR period_type IN ('weekday' AS weekday_avg, 'weekend' AS weekend_avg)
)