# Single-Process PaaS & Custom CA TLS

## Concept

Free PaaS containers (e.g. Render's 512 MB web service) rarely allow a second background worker process, and managed Postgres/Valkey providers (e.g. Aiven) often sign their TLS certificates with a per-project CA instead of a public root CA.

## Why it matters

- Running two NestJS processes inside 512 MB RAM risks OOM (especially with Argon2id + sharp). Combining `ApiModule` and `WorkerModule` into one process (`CombinedModule`) keeps RAM under ~200 MB while leaving the separate production entrypoints untouched.
- In `node-postgres` (`pg`), passing `ssl: { ca }` alongside a `DATABASE_URL` containing `?sslmode=require` fails silently because `pg-connection-string` overwrites `ssl` with `{}`. Stripping `sslmode` when `DATABASE_CA_CERT` is set keeps strict verification (`rejectUnauthorized: true`) without disabling TLS checks or overriding the container's global CA bundle.

## In our codebase

- Combined entrypoint: `apps/backend/src/combined.module.ts`, `apps/backend/src/main.combined.ts`
- Postgres CA helper: `apps/backend/src/shared/infrastructure/persistence/postgres-pool-config.ts`
- Redis/BullMQ CA helper: `apps/backend/src/shared/infrastructure/redis/redis-connection-options.ts`
- Cloud container + Blueprint: `apps/backend/Dockerfile`, `apps/backend/scripts/start-cloud.mts`, `render.yaml`
