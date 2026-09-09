# Guardian Connector Workspace

This directory is a multi-repository development workspace. Each project is an independent Git repository with its own dependencies, conventions, and validation commands:

- `/workspace/gc-deploy`: deployment and infrastructure configuration (Auth0, Azure, CapRover, warehouse).
- `/workspace/gc-docs`: Docusaurus documentation site (pnpm).
- `/workspace/gc-explorer`: Nuxt app exploring Guardian Connector data views (pnpm, Drizzle, Postgres, Vitest, Playwright).
- `/workspace/gc-landing-page`: Nuxt landing-page app (pnpm, Drizzle, Postgres, Node 20).
- `/workspace/gc-scripts-hub`: Windmill Python scripts and connectors (requires Python 3.11 and tox; these are intentionally not part of the initial workspace baseline).

Before inspecting or editing a project, read the `AGENTS.md` or `CONTRIBUTING.md` in that project's root and follow it in addition to this file. Project guidance takes precedence for files within that project.

## Databases

- Development Postgres runs as the `db` Compose service: host `db`, port `5432`, user `postgres`, password `postgres`. Explorer uses `guardianconnector` for persistent configuration and internal tables (including incidents), and `warehouse` for replaceable seeded development data. The `NUXT_DB_*`, `NUXT_CONFIG_DATABASE`, and `NUXT_DATABASE` variables are already set for this split.
- Test databases live on the same `db` server: `test_warehouse` (seeded from `gc-explorer/tests/db-seed`) and `guardianconnector_test` (created empty; Playwright globalSetup seeds it). Never point tests at either development database.

## Validation quick reference

Run inside each repository:

- `gc-docs`: `pnpm typecheck`, `pnpm build`
- `gc-explorer`: `pnpm lint`, `pnpm test:unit`, `pnpm build` (E2E requires the host Docker stack or `NUXT_TEST` env support — see TODO in gc-workspace)
- `gc-landing-page`: `pnpm lint`, `pnpm build`
- `gc-scripts-hub`: add its required Python 3.11/tox toolchain first, then run `tox -e <env>` for the connector under change (some envs need services until pending PRs land)

Keep changes scoped to the repository responsible for the behavior. Check Git status and run validation separately in every repository you modify. Do not assume commands run from `/workspace` apply across repositories, and never commit generated files, dependencies, secrets, or local environment files.
