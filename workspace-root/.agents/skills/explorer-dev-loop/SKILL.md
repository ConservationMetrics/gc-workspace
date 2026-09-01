---
name: explorer-dev-loop
description: Run, test, and iterate on the gc-explorer Nuxt app inside the workspace — dev server, unit tests, migrations, and the limits of E2E testing without Docker.
---

# gc-explorer dev loop

Work in `/workspace/gc-explorer` (pnpm; dependencies installed by bootstrap).

## Dev server

```sh
pnpm dev --host 0.0.0.0
```

Binds `:3000`, published to `localhost:3000` on the host. The `NUXT_DB_*`
environment variables already target the Compose `db` service (database
`guardianconnector`).

## Schema and migrations (Drizzle)

```sh
pnpm db:generate   # generate migrations from server/database/schema.ts
pnpm db:migrate    # apply migrations against NUXT_DB_*
pnpm db:pull       # introspect an existing database
```

## Unit tests

```sh
pnpm test:unit     # vitest
```

## E2E tests (Playwright) — current limits

`pnpm test:e2e` expects the Docker test stack (`docker-compose.tests.yml`),
which cannot run inside this workspace (no Docker socket or Docker-in-Docker).
Until gc-explorer gains a `NUXT_TEST`-style mode that boots the Nuxt server
directly and points at the Compose `db` service (tracked in gc-workspace
`TODO.md`), run E2E from the host checkout:

```sh
cd gc-explorer && ./run-local-docker-tests.sh
```

The `db` Compose service already hosts that stack's databases
(`test_warehouse` seeded from `tests/db-seed`, plus an empty
`guardianconnector_test` for fixtures — deliberately distinct from the dev
`guardianconnector` database), so migration and seed logic can be exercised
in-workspace:

```sh
PGPASSWORD=postgres psql -h db -U postgres -d test_warehouse -c '\dt'
```
