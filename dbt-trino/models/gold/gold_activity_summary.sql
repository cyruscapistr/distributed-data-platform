{{ config(
    materialized='table',
    properties={
      "format": "'PARQUET'"
    }
) }}

SELECT
    a.actcode_text,
    f.year,
    AVG(f.avg_hrs_per_day) AS avg_female_hrs,
    AVG(m.avg_hrs_per_day) AS avg_male_hrs
FROM {{ ref('silver_female_time_all') }} f
JOIN {{ ref('silver_male_time_all') }} m
    ON f.actcode_code = m.actcode_code AND f.year = m.year
JOIN {{ ref('silver_activities') }} a
    ON f.actcode_code = a.actcode_code
GROUP BY a.actcode_text, f.year
ORDER BY f.year, a.actcode_text