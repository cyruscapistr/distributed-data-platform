{{ config(materialized='table') }}

SELECT
  actcode_code,
  actcode_text,
  female_avg,
  male_avg
FROM (
  SELECT actcode_code, actcode_text, gender, avg_hrs_per_day
  FROM {{ ref('time_spent') }}
  WHERE period_type = 'all'
)
PIVOT (
  AVG(avg_hrs_per_day)
  FOR gender IN ('female' AS female_avg, 'male' AS male_avg)
)