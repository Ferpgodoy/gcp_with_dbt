{{ config(
    materialized='incremental',
    schema='gold',
    alias='positions',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

SELECT
    DATE({{ var("year") }}, 1, 1) AS year_partition,
    CURRENT_TIMESTAMP() AS insert_datetime,
    election_year,
    election_code,
    election_description,
    election_date,
    inauguration_date,
    state_code,
    election_unit_code,
    election_unit_name,
    position_code,
    position_description,
    quantity_positions
FROM {{ ref('silver_positions') }}
WHERE year_partition = DATE({{ var("year") }}, 1, 1)
