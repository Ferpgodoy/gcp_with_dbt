{{ config(
    materialized='table',
    schema='gold',
    alias='candidates_unified'
) }}

WITH t1 AS (
    SELECT 
        c.*, 
        -- Sum of asset values per candidate (nulls treated as 0)
        SUM(COALESCE(asset.asset_value, 0)) AS asset_value
    FROM {{ ref('gold_candidates_scd') }} c
    LEFT JOIN UNNEST(candidate_assets) AS asset
    WHERE turn_number = 1
    GROUP BY ALL
)

SELECT
    MIN(candidate_full_name) AS candidate_full_name,
    MIN(candidate_short_name) AS candidate_short_name,
    MIN(birth_date) AS birth_date,
    MIN(birth_state) AS birth_state,
    voter_code,
    ARRAY_AGG(
        STRUCT(
            election_year,
            election_description,
            state_code,
            election_unit_code,
            election_unit_name,
            position_code,
            position_description,
            candidate_code,
            party_number,
            party_name,
            asset_value
        )
    ) AS candidate_evolution
FROM t1
GROUP BY voter_code
