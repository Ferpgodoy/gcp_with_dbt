{{ config(
    materialized='incremental',
    schema='silver',
    alias='revocation_reason',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT 
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        ca.CD_ELEICAO AS election_code,
        ca.SQ_CANDIDATO AS candidate_code,
        ROW_NUMBER() OVER(PARTITION BY ca.CD_ELEICAO, ca.SQ_CANDIDATO ORDER BY ca.SQ_CANDIDATO) AS revocation_number,
        ca.TP_MOTIVO AS reason_type,
        ca.DS_TP_MOTIVO AS reason_type_description,
        ca.CD_MOTIVO AS reason_code,
        ca.DS_MOTIVO AS reason_description
    FROM {{ ref('bronze_revocation_reason') }} ca
    WHERE ca.year_partition = DATE({{ var("year") }}, 1, 1)
      AND ca.ANO_ELEICAO = {{ var("year") }}
      AND ca.CD_TIPO_ELEICAO = 2
)

SELECT *
FROM source_data
