# inti_backend

## Versión endurecida (sin cambios de UX)

Esta versión prioriza **integridad de datos** y **seguridad operativa** manteniendo el mismo comportamiento de cara al usuario final.

### 1) Seed seguro por defecto

El script `seed.py` ahora corre en **modo seguro** y **no borra datos** a menos que se indique explícitamente.

- Ejecución segura (no destructiva):

```bash
python seed.py
```

- Reset destructivo intencional:

```bash
python seed.py --allow-reset
```

- Reset destructivo con backup automático previo:

```bash
python seed.py --allow-reset --backup-before-reset --backup-dir backups
```

> El backup usa `pg_dump` y se guarda con timestamp antes de truncar tablas.

### 2) Mejoras anti-pérdida de datos en infraestructura

En `docker-compose.yml` se agregaron ajustes de robustez:

- **PostgreSQL**
  - `healthcheck` con `pg_isready`.
  - `stop_grace_period: 60s` para permitir apagado ordenado.
- **Redis**
  - `appendonly yes` para persistencia AOF.
  - `appendfsync everysec` para balancear durabilidad/performance.
  - snapshots periódicos (`--save`) para recuperación adicional.

## Objetivo

Reducir pérdidas accidentales por tareas de mantenimiento/seed y fortalecer persistencia sin alterar la experiencia de uso del sistema.

## Despliegue

Para desplegar esta versión en servidor, seguí la guía en `DEPLOY.md`.
