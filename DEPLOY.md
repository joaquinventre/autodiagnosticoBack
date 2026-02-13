# Guía de despliegue – versión endurecida (sin cambios de UX)

Este documento describe cómo desplegar en servidor la versión con mejoras de seguridad/persistencia y seed en modo seguro.

## 1) Prerrequisitos

- Docker y Docker Compose plugin instalados.
- Acceso al repo en el servidor.
- Red Docker existente `inti-network` (este proyecto la declara como `external: true`).
- Archivo `.env` completo en el root del proyecto.

> Si la red no existe:

```bash
docker network create inti-network
```

## 2) Variables mínimas en `.env`

Verificá al menos:

- `DATABASE_URL`
- `DATABASE_USER`
- `DATABASE_DB`
- `DATABASE_PASSWORD`
- `POSTGRES_BACKEND_PORT` (si no, usa 5435 por defecto)
- `REDIS_PASSWORD`

Tomá como base `.env-example`.

## 3) Backup previo recomendado (producción)

Antes de actualizar, guardá backup de base:

```bash
mkdir -p backups
pg_dump "$DATABASE_URL" -Fc -f "backups/pre_deploy_$(date +%Y%m%d_%H%M%S).dump"
```

Opcional Redis (si necesitás conservar snapshot manual):

```bash
docker compose exec redis redis-cli -a "$REDIS_PASSWORD" BGSAVE
```

## 4) Actualización de código

```bash
git fetch --all
git pull --rebase
```

## 5) Build y despliegue

```bash
docker compose build --no-cache inti celery
docker compose up -d db redis
docker compose up -d inti celery
```

## 6) Migraciones de base de datos

Si esta versión (o próximas) trae migraciones alembic, ejecutalas:

```bash
docker compose exec inti alembic upgrade head
```

## 7) Verificaciones post-despliegue

Estado de servicios:

```bash
docker compose ps
```

Logs en vivo:

```bash
docker compose logs -f inti db redis celery
```

Chequeo de health de Postgres:

```bash
docker inspect --format='{{json .State.Health}}' inti-postgres
```

## 8) Uso seguro del seed (MUY IMPORTANTE)

En esta versión, `seed.py` ya no borra datos por defecto.

### Seed no destructivo (recomendado)

```bash
docker compose exec inti python seed.py
```

### Seed destructivo (solo mantenimiento controlado)

```bash
docker compose exec inti python seed.py --allow-reset
```

### Seed destructivo con backup automático previo

```bash
docker compose exec inti python seed.py --allow-reset --backup-before-reset --backup-dir backups
```

## 9) Rollback básico

1. Volver al commit/tag anterior.
2. Rebuild + up de servicios.
3. Restaurar backup si fuera necesario:

```bash
pg_restore -d "$DATABASE_URL" -c "backups/<archivo>.dump"
```

## 10) Recomendaciones operativas

- Ejecutar seed destructivo solo en ventanas de mantenimiento.
- Mantener rotación de backups (`cron` + retención).
- Monitorear reinicios de contenedores y latencia de DB/Redis tras deploy.
