{{ config(
    materialized='incremental',
    schema='silver',
    alias='positions',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        p.ANO_ELEICAO AS election_year,
        p.CD_ELEICAO AS election_code,
        p.DS_ELEICAO AS election_description,
        p.DT_ELEICAO AS election_date,
        p.DT_POSSE AS inauguration_date,
        p.SG_UF AS state_code,
        p.SG_UE AS election_unit_code,
        p.NM_UE AS election_unit_name,
        p.CD_CARGO AS position_code,
        p.DS_CARGO AS position_description,
        p.QT_VAGA AS quantity_positions
    FROM {{ ref('bronze_positions') }} p
    WHERE p.year_partition = DATE({{ var("year") }}, 1, 1)
      AND p.ANO_ELEICAO = {{ var("year") }}
      AND p.CD_TIPO_ELEICAO = 2
    QUALIFY ROW_NUMBER() OVER(PARTITION BY p.CD_ELEICAO, p.SG_UE, p.CD_CARGO) = 1
)

SELECT *
FROM source_data
