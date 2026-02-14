#!/bin/bash
# scripts/run.sh
# Script para levantar los contenedores con el entorno adecuado

set -e

cd "$(dirname "$0")/.."

MODE=${1:-development}

echo "Modo: $MODE"
echo "Desde: $(pwd)"

if [ -f ".env.$MODE" ]; then
    cp ".env.$MODE" .env
    echo "Usando .env.$MODE"
else
    echo "Error: No existe .env.$MODE en $(pwd)"
    exit 1
fi

export ENVIRONMENT=$MODE

docker compose up -d

echo "Contenedores levantados en modo $MODE"
docker compose ps
