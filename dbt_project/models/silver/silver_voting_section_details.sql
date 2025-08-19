{{ config(
    materialized='incremental',
    schema='silver',
    alias='voting_section_details',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        vsd.ANO_ELEICAO AS election_year,
        vsd.NR_TURNO AS turn_number,
        vsd.CD_ELEICAO AS election_code,
        vsd.DS_ELEICAO AS election_description,
        vsd.DT_ELEICAO AS election_date,
        vsd.SG_UF AS state_code,
        vsd.SG_UE AS election_unit_code,
        vsd.NM_UE AS election_unit_name,
        vsd.NR_ZONA AS election_zone_code,
        vsd.NR_SECAO AS election_session_code,
        vsd.CD_CARGO AS position_code,
        vsd.DS_CARGO AS position_description,
        vsd.QT_APTOS AS quantity_eligible_votes,
        vsd.QT_COMPARECIMENTO AS quantity_turnout_votes,
        vsd.QT_ABSTENCOES AS quantity_abstentions_votes,
        vsd.QT_VOTOS_NOMINAIS AS quantity_nominal_votes,
        vsd.QT_VOTOS_BRANCOS AS quantity_blank_votes,
        vsd.QT_VOTOS_NULOS AS quantity_null_votes,
        vsd.QT_VOTOS_LEGENDA AS quantity_party_votes,
        vsd.QT_VOTOS_ANULADOS_APU_SEP AS quantity_judicial_annulled_votes
    FROM {{ ref('bronze_voting_section_details') }} vsd
    WHERE vsd.year_partition = DATE({{ var("year") }}, 1, 1)
      AND vsd.ANO_ELEICAO = {{ var("year") }}
      AND vsd.CD_TIPO_ELEICAO = 2
    QUALIFY ROW_NUMBER() OVER(
        PARTITION BY vsd.CD_ELEICAO, vsd.SG_UE, vsd.NR_ZONA, vsd.NR_SECAO, vsd.CD_CARGO
        ORDER BY vsd.CD_CARGO
    ) = 1
)

SELECT *
FROM source_data
