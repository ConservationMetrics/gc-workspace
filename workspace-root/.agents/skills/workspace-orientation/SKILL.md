---
name: workspace-orientation
description: Orient yourself in the Guardian Connector multi-repo workspace — what lives where, how the container is shaped, and how to validate each repository.
---

# Workspace orientation

You are inside a containerized, multi-repository development workspace at `/workspace`. There is no Docker socket, no Docker-in-docker, and no host filesystem access: anything requiring the Docker daemon must run on the host.

## Repositories

| Path | Stack | Package manager | Validation |
| --- | --- | --- | --- |
| `/workspace/gc-deploy` | deployment config (Auth0, Azure, CapRover, warehouse) | none | review only |
| `/workspace/gc-docs` | Docusaurus docs site | pnpm | `pnpm typecheck`, `pnpm build` |
| `/workspace/gc-explorer` | Nuxt data-exploration app, Drizzle + Postgres, Vitest, Playwright | pnpm | `pnpm lint`, `pnpm test:unit`, `pnpm build` |
| `/workspace/gc-landing-page` | Nuxt landing page, Drizzle + Postgres, Node 20 | pnpm | `pnpm lint`, `pnpm build` |
| `/workspace/gc-scripts-hub` | Windmill Python scripts/connectors, Python 3.11 | none (tox) | `tox -e <env>` per connector |

Always read the repo's own `AGENTS.md` / `CONTRIBUTING.md` before editing it; it takes precedence.

## Databases

- Dev: host `db`, user/password `postgres`/`postgres`, database `guardianconnector`. `NUXT_DB_*` env vars already point here.
- Test (same `db` server, logical isolation): databases `test_warehouse` (warehouse seed) and `guardianconnector_test` (app fixtures; deliberately distinct from the dev `guardianconnector` database). Seeded from `gc-explorer/tests/db-seed` by `/usr/local/bin/gc-workspace-seed-testdb`.

## Rules of engagement

- Changes stay scoped to the repo that owns the behavior; run Git status and validation per repo.
- Never commit secrets, `.env` files, dependencies, or generated artifacts.
- Dev servers must bind `0.0.0.0` to be reachable through the published ports (3000 explorer, 8080 landing page, 3001 docs).
- Container image and Compose changes are made from the host checkout and require a rebuild (`devcontainer up --rebuild` or your editor's equivalent).
