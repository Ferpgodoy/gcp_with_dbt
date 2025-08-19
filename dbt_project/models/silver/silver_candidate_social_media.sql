{{ config(
    materialized='incremental',
    schema='silver',
    alias='candidate_social_media',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT 
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        ca.AA_ELEICAO AS election_code,
        ca.SQ_CANDIDATO AS candidate_code,
        ca.NR_ORDEM_REDE_SOCIAL AS social_media_number,
        ca.DS_URL AS social_media_url
    FROM {{ ref('bronze_candidate_social_media') }} ca
    WHERE ca.year_partition = DATE({{ var("year") }}, 1, 1)
      AND ca.AA_ELEICAO = {{ var("year") }}
      AND ca.CD_TIPO_ELEICAO = 2
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY ca.CD_ELEICAO, ca.SQ_CANDIDATO, ca.NR_ORDEM_REDE_SOCIAL
        ORDER BY ca.NR_ORDEM_REDE_SOCIAL
    ) = 1
)

SELECT *
FROM source_data
