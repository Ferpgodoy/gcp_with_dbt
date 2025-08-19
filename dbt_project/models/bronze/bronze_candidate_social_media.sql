{{ config(
    materialized='incremental',
    schema='bronze',
    alias='candidate_social_media',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

SELECT
    *,
    DATE({{ var("year") }}, 1, 1) AS year_partition,
    CURRENT_TIMESTAMP() AS insert_datetime
FROM {{ source('raw', 'candidate_social_media') }}
QUALIFY RANK() OVER (ORDER BY _FILE_NAME DESC) = 1
