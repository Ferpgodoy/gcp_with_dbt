{{ config(
    materialized='incremental',
    schema='gold',
    alias='electorate_profile_aggregated',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

SELECT
    DATE({{ var("year") }}, 1, 1) AS year_partition,
    CURRENT_TIMESTAMP() AS insert_datetime,
    state_code,
    city_code,
    city_name,
    election_zone_number,
    gender_code,
    gender_description,
    age_range_code,
    age_range_description,
    education_level_code,
    education_level_description,
    race_code,
    race_description,
    SUM(quantity_electors) AS quantity_electors,
    SUM(quantity_biometric_electors) AS quantity_biometric_electors,
    SUM(quantity_disabled_electors) AS quantity_disabled_electors
FROM {{ ref('silver_electorate_profile') }}
WHERE year_partition = DATE({{ var("year") }}, 1, 1)
GROUP BY ALL
