#!/bin/bash
# Script para criar external tables no BigQuery via dbt_external_tables

# Carrega variáveis do .env
export $(grep -v '^#' ".env" | xargs)

# Vai para a pasta do projeto dbt
cd "dbt_project" || exit 1

# Roda a macro stage_external_sources com variáveis
dbt run-operation stage_external_sources --vars '{"year": 2024, "ext_full_refresh": true}'

# Roda os modelos dbt com variáveis
dbt run --vars '{"year": 2024}'

# Gera documentação
dbt docs generate --vars '{"year": 2024}'

# Gera um servidor local para visualizar a documentação
dbt docs serve --port 8080
