# BDNS Deploy

Configuracion de infraestructura y despliegue del ecosistema BDNS. Orquesta todos los servicios mediante Docker Compose.

## Arquitectura

```
                    ┌─────────────────┐
                    │   bdns_deploy   │
                    │   (este repo)   │
                    └────────┬────────┘
                             │ docker-compose.yml
              ┌──────────────┼──────────────┐
              │              │              │
     ┌────────▼───┐  ┌──────▼─────┐  ┌─────▼──────┐
     │  bdns_core  │  │  bdns_etl  │  │bdns_portal │
     │  (libreria) │  │ (ETL admin)│  │(portal web)│
     └──────┬──────┘  └──────┬─────┘  └─────┬──────┘
            │                │               │
            └────────┬───────┴───────────────┘
                     │
         ┌───────────┼───────────┐
         │           │           │
    ┌────▼───┐  ┌────▼───┐      │
    │Postgres│  │ Redis  │      │
    │  :5433 │  │ :6379  │      │
    └────────┘  └────────┘      │
```

## Servicios y Puertos

| Servicio | Puerto Host | Puerto Contenedor | Descripción |
|---|:---:|:---:|---|
| **postgres** | 5433 | 5432 | PostgreSQL 15 - base de datos compartida |
| **redis** | 6379 | 6379 | Cache y sesiones |
| **portal-backend** | 8001 | 8000 | API GraphQL pública (bdns_portal) |
| **portal-frontend** | 3000 | 3000 | Frontend Vue del portal público |
| **etl-backend** | 8002 | 8000 | API REST admin ETL |
| **etl-frontend** | 3002 | 3002 | Panel de administración ETL (Vue) |
| **sync-backend** | 8003 | 8000 | API REST sincronización incremental |

> **Nota**: Los servicios backend comparten la red Docker interna `bdns_network` para comunicación entre ellos.

## Requisitos

- Docker y Docker Compose v2+
- Los repos hermanos clonados en el mismo directorio padre:

```
~/dev/
├── bdns_core/       git clone git@github.com:PepeluiMoreno/bdns_core.git
├── bdns_etl/        git clone git@github.com:PepeluiMoreno/bdns_etl.git
├── bdns_portal/     git clone git@github.com:PepeluiMoreno/bdns_portal.git
└── bdns_deploy/     git clone git@github.com:PepeluiMoreno/bdns_deploy.git
```

## Inicio rapido

```bash
# 1. Copiar configuracion de entorno
cp .env.example .env
# Editar .env con tus valores

# 2. Levantar todos los servicios
make up

# 3. Ver logs
make logs

# 4. Acceder
#    Portal:     http://localhost:3000
#    GraphQL:    http://localhost:8008/graphql
#    ETL Admin:  http://localhost:3001
```

## Comandos

```
make up        Levantar servicios
make down      Detener servicios
make logs      Ver logs en tiempo real
make rebuild   Reconstruir imagenes e iniciar
make dev       Levantar con .env.development
make prod      Levantar con .env.production
make ps        Ver estado de contenedores
make clean     Eliminar volumenes y contenedores
```

## Configuracion

| Archivo | Descripcion |
|---|---|
| `.env.example` | Plantilla con valores por defecto (versionado) |
| `.env.development` | Configuracion de desarrollo (git-ignored) |
| `.env.production` | Configuracion de produccion (git-ignored) |
| `.env` | Configuracion activa, copiada por `make dev` o `make prod` |

## Variables de entorno principales

```bash
ENVIRONMENT=development

# PostgreSQL
POSTGRES_USER=bdns
POSTGRES_PASSWORD=bdns
POSTGRES_DB=bdns
POSTGRES_PORT=5433

# Redis
REDIS_PORT=6379
REDIS_PASSWORD=cambiar-en-produccion

# JWT (compartido entre portal y ETL)
JWT_SECRET_KEY=cambiar-en-produccion

# Puertos
PORTAL_API_PORT=8008
PORTAL_FRONTEND_PORT=3000
ETL_FRONTEND_PORT=3001

# Sincronización ETL
SYNC_DIAS_TRAS_CIERRE=720  # Días tras cierre para excluir convocatorias (2 años)
```

## Estructura

```
bdns_deploy/
├── docker-compose.yml      # Orquestacion de todos los servicios
├── Makefile                # Comandos de gestion
├── .env.example            # Template de configuracion
├── postgres/
│   └── Dockerfile          # PostgreSQL 15 + contrib
├── redis/
│   ├── Dockerfile          # Redis 7 Alpine
│   └── redis.conf          # Configuracion Redis
└── scripts/
    ├── docker-entrypoint.sh  # Entrypoint compartido (wait for DB + bootstrap)
    └── run.sh                # Script para levantar por entorno
```

## Licencia

MIT
