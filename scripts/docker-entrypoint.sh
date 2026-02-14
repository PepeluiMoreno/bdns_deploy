#!/bin/bash
# docker-entrypoint.sh

set -e

_log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

_log "Iniciando entrypoint"
_log "Entorno detectado: ${ENVIRONMENT:-no definido}"

until PGPASSWORD=$POSTGRES_PASSWORD psql -h postgres -U $POSTGRES_USER -d $POSTGRES_DB -c '\q' 2>/dev/null; do
    _log "Esperando a PostgreSQL..."
    sleep 1
done
_log "PostgreSQL listo"

until redis-cli -h redis ping 2>/dev/null | grep -q PONG; do
    _log "Esperando a Redis..."
    sleep 1
done
_log "Redis listo"

_log "Verificando bootstrap de base de datos"
python -c "
import asyncio
import logging
from bdns_core.db.bootstrap import bootstrap_if_needed
logging.basicConfig(level=logging.INFO)
asyncio.run(bootstrap_if_needed())
"

if command -v alembic &> /dev/null && [ -f "alembic.ini" ]; then
    _log "Ejecutando migraciones Alembic"
    alembic upgrade head
    _log "Migraciones completadas"
fi

_log "Iniciando: $@"
exec "$@"
