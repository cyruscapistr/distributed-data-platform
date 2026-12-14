{{ config(materialized='table') }}

SELECT
  payload.actcode_code,
  payload.actcode_text
FROM {{ source('bronze', 'activities') }} 