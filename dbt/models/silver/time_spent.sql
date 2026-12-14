-- Partitioning by year and actcode_code
{{ config(
    materialized='table',
    properties={
      "format": "'PARQUET'",
      "partitioning": "ARRAY['year', 'actcode_code']"
    }
) }}

SELECT
  t.year,
  t.actcode_code,
  a.actcode_text,
  t.gender,
  t.period_type,
  t.avg_hrs_per_day
FROM (
  SELECT payload.year, payload.actcode_code, 'female' AS gender, 'all' AS period_type, payload.avg_hrs_per_day
    FROM {{ source('bronze', 'female_time_all') }}
  UNION ALL
  SELECT payload.year, payload.actcode_code, 'male', 'all', payload.avg_hrs_per_day
    FROM {{ source('bronze', 'male_time_all') }}
  UNION ALL
  SELECT payload.year, payload.actcode_code, 'female', 'weekday', payload.avg_hrs_per_day
    FROM {{ source('bronze', 'female_time_weekday') }}
  UNION ALL
  SELECT payload.year, payload.actcode_code, 'male', 'weekday', payload.avg_hrs_per_day
    FROM {{ source('bronze', 'male_time_weekday') }}
  UNION ALL
  SELECT payload.year, payload.actcode_code, 'female', 'weekend', payload.avg_hrs_per_day
    FROM {{ source('bronze', 'female_time_weekend') }}
  UNION ALL
  SELECT payload.year, payload.actcode_code, 'male', 'weekend', payload.avg_hrs_per_day
    FROM {{ source('bronze', 'male_time_weekend') }}
) t
LEFT JOIN {{ ref('activities') }} a
  ON t.actcode_code = a.actcode_code