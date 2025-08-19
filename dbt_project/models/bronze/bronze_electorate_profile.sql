{{ config(
    materialized='incremental',
    schema='bronze',
    alias='electorate_profile',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

SELECT
    *,
    DATE({{ var("year") }}, 1, 1) AS year_partition,
    CURRENT_TIMESTAMP() AS insert_datetime
FROM {{ source('raw', 'electorate_profile') }}
QUALIFY RANK() OVER (ORDER BY _FILE_NAME DESC) = 1
