{{ config(
    materialized='incremental',
    schema='silver',
    alias='electorate_profile',
    partition_by={"field": "year_partition", "data_type": "date"},
    incremental_strategy='insert_overwrite'
) }}

WITH source_data AS (
    SELECT
        DATE({{ var("year") }}, 1, 1) AS year_partition,
        CURRENT_TIMESTAMP() AS insert_datetime,
        ep.SG_UF AS state_code,
        ep.CD_MUNICIPIO AS city_code,
        ep.NM_MUNICIPIO AS city_name,
        ep.NR_ZONA AS election_zone_number,
        ep.CD_GENERO AS gender_code,
        ep.DS_GENERO AS gender_description,
        ep.CD_ESTADO_CIVIL AS marital_status_code,
        ep.DS_ESTADO_CIVIL AS marital_status_description,
        ep.CD_FAIXA_ETARIA AS age_range_code,
        ep.DS_FAIXA_ETARIA AS age_range_description,
        ep.CD_GRAU_ESCOLARIDADE AS education_level_code,
        ep.DS_GRAU_ESCOLARIDADE AS education_level_description,
        ep.CD_RACA_COR AS race_code,
        ep.DS_RACA_COR AS race_description,
        ep.CD_IDENTIDADE_GENERO AS gender_identity_code,
        ep.DS_IDENTIDADE_GENERO AS gender_identity_description,
        ep.CD_QUILOMBOLA AS quilombo_community_code,
        ep.DS_QUILOMBOLA AS quilombo_community_description,
        ep.CD_INTERPRETE_LIBRAS AS libras_interpreter_code,
        ep.DS_INTERPRETE_LIBRAS AS libras_interpreter_description,
        ep.QT_ELEITORES_PERFIL AS quantity_electors,
        ep.QT_ELEITORES_BIOMETRIA AS quantity_biometric_electors,
        ep.QT_ELEITORES_DEFICIENCIA AS quantity_disabled_electors
    FROM {{ ref('bronze_electorate_profile') }} ep
    WHERE ep.year_partition = DATE({{ var("year") }}, 1, 1)
      AND ep.ANO_ELEICAO = {{ var("year") }}
)

SELECT *
FROM source_data
