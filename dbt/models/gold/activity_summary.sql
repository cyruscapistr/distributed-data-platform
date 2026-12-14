{{ config(materialized='table') }}

SELECT
  actcode_code,
  actcode_text,
  AVG(avg_hrs_per_day) AS avg_hrs_per_day,
  MIN(avg_hrs_per_day) AS min_hrs,
  MAX(avg_hrs_per_day) AS max_hrs
FROM {{ ref('time_spent') }}
WHERE period_type = 'all'
GROUP BY actcode_code, actcode_text