{{ config(
    materialized='incremental',
    schema='silver',
    alias='candidate_assets',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT 
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        ca.CD_ELEICAO AS election_code,
        ca.SQ_CANDIDATO AS candidate_code,
        ca.NR_ORDEM_BEM_CANDIDATO AS candidate_asset_number,
        ca.CD_TIPO_BEM_CANDIDATO AS asset_type_code,
        ca.DS_TIPO_BEM_CANDIDATO AS asset_type_description,
        ca.DS_BEM_CANDIDATO AS asset_description,
        ca.VR_BEM_CANDIDATO AS asset_value
    FROM {{ ref('bronze_candidate_assets') }} ca
    WHERE ca.year_partition = DATE({{ var("year") }}, 1, 1)
      AND ca.ANO_ELEICAO = {{ var("year") }}
      AND ca.CD_TIPO_ELEICAO = 2
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY ca.CD_ELEICAO, ca.SQ_CANDIDATO, ca.NR_ORDEM_BEM_CANDIDATO
        ORDER BY ca.NR_ORDEM_BEM_CANDIDATO
    ) = 1
)

SELECT *
FROM source_data
