{{ config(
    materialized='table',
    properties={
      "format": "'PARQUET'",
      "partitioning": "ARRAY['year', 'actcode_code']"
    }
) }}

SELECT
    CAST(year AS INTEGER) AS year,
    CAST(actcode_code AS BIGINT) AS actcode_code,
    CAST(avg_hrs_per_day AS DECIMAL(4,2)) AS avg_hrs_per_day
FROM {{ source('polaris', 'female_time_all') }}
WHERE actcode_code IS NOT NULL