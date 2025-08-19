{{ config(
    materialized='incremental',
    schema='gold',
    alias='candidates_scd',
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
        candidate_code,
        candidate_full_name,
        candidate_short_name,
        association_type,
        party_number,
        party_code,
        party_name,
        coalition_code,
        coalition_name,
        coalition_composition,
        birth_state,
        birth_date,
        voter_code
    FROM {{ ref('silver_candidates') }}
    WHERE year_partition = DATE({{ var("year") }}, 1, 1)
),

t2 AS (
    SELECT 
        election_code,
        candidate_code,
        ARRAY_AGG(STRUCT(
            candidate_asset_number,
            asset_type_code,
            asset_type_description,
            asset_description,
            asset_value
        )) AS candidate_assets
    FROM {{ ref('silver_candidate_assets') }}
    WHERE year_partition = DATE({{ var("year") }}, 1, 1)
    GROUP BY 1, 2
),

t3 AS (
    SELECT 
        election_code,
        candidate_code,
        ARRAY_AGG(STRUCT(
            social_media_number,
            social_media_url
        )) AS social_media
    FROM {{ ref('silver_candidate_social_media') }}
    WHERE year_partition = DATE({{ var("year") }}, 1, 1)
    GROUP BY 1, 2
),

t4 AS (
    SELECT 
        election_code,
        candidate_code,
        ARRAY_AGG(STRUCT(
            revocation_number,
            reason_type,
            reason_type_description,
            reason_code,
            reason_description
        )) AS revocation_reason
    FROM {{ ref('silver_revocation_reason') }}
    WHERE year_partition = DATE({{ var("year") }}, 1, 1)
    GROUP BY 1, 2
),

t5 AS (
    SELECT 
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        c.*,
        ca.candidate_assets,
        csm.social_media,
        rr.revocation_reason
    FROM t1 c
    LEFT JOIN t2 ca
      ON c.candidate_code = ca.candidate_code
     AND c.election_code = ca.election_code
    LEFT JOIN t3 csm
      ON c.candidate_code = csm.candidate_code
     AND c.election_code = csm.election_code
    LEFT JOIN t4 rr
      ON c.candidate_code = rr.candidate_code
     AND c.election_code = rr.election_code
)

SELECT *
FROM t5
