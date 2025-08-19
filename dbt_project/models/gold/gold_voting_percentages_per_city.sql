{{ config(
    materialized='incremental',
    schema='gold',
    alias='voting_percentages_per_city',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH t1 AS (
    SELECT 
        election_year,
        turn_number,
        election_code,
        election_description,
        election_date,
        state_code,
        election_unit_code,
        election_unit_name,
        position_code,
        position_description,
        SUM(quantity_eligible_votes) AS quantity_eligible_votes,
        SUM(quantity_abstentions_votes) AS quantity_abstentions_votes,
        SUM(quantity_turnout_votes) AS quantity_turnout_votes,
        SUM(quantity_blank_votes) AS quantity_blank_votes,
        SUM(quantity_null_votes) AS quantity_null_votes,
        SUM(quantity_party_votes) AS quantity_party_votes
    FROM {{ ref('silver_voting_section_details') }}
    WHERE year_partition = DATE({{ var("year") }}, 1, 1)
    GROUP BY ALL
),

t2 AS (
    SELECT 
        *,
        CASE 
            WHEN quantity_eligible_votes = 0 THEN NULL
            ELSE quantity_abstentions_votes / quantity_eligible_votes
        END AS abstentions_percentage,
        CASE 
            WHEN quantity_turnout_votes = 0 THEN NULL
            ELSE quantity_blank_votes / quantity_turnout_votes
        END AS blank_percentage,
        CASE 
            WHEN quantity_turnout_votes = 0 THEN NULL
            ELSE quantity_null_votes / quantity_turnout_votes
        END AS null_percentage,
        CASE 
            WHEN quantity_turnout_votes = 0 THEN NULL
            ELSE quantity_party_votes / quantity_turnout_votes
        END AS party_percentage
    FROM t1
)

SELECT 
    DATE({{ var("year") }}, 1, 1) AS year_partition,
    CURRENT_TIMESTAMP() AS insert_datetime,
    election_year,
    turn_number,
    election_code,
    election_description,
    election_date,
    state_code,
    election_unit_code,
    election_unit_name,
    ARRAY_AGG(STRUCT(
        position_code, 
        position_description,
        abstentions_percentage,
        blank_percentage,
        null_percentage,
        party_percentage
    )) AS percentages
FROM t2
GROUP BY ALL
