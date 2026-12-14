{{ config(materialized='table') }}

SELECT
  actcode_code,
  actcode_text,
  AVG(CAST(avg_hrs_per_day AS DOUBLE)) AS avg_hrs_per_day,
  MIN(CAST(avg_hrs_per_day AS DOUBLE)) AS min_hrs,
  MAX(CAST(avg_hrs_per_day AS DOUBLE)) AS max_hrs
FROM {{ ref('time_spent') }}
WHERE period_type = 'all'
GROUP BY
  actcode_code,
  actcode_text