# Guardian Connector Workspace

This directory is a multi-repository development workspace. Each project is an independent Git repository with its own dependencies, conventions, and validation commands:

- `/workspace/gc-deploy`: deployment and infrastructure configuration (Auth0, Azure, CapRover, warehouse).
- `/workspace/gc-docs`: Docusaurus documentation site (pnpm).
- `/workspace/gc-explorer`: Nuxt app exploring Guardian Connector data views (pnpm, Drizzle, Postgres, Vitest, Playwright).
- `/workspace/gc-forge`: CMI infrastructure and operations tooling for managed Guardian Connector deployments.
- `/workspace/gc-home`: Nuxt app for accessing Guardian Connector apps and browsing shared files.
- `/workspace/gc-landing-page`: Nuxt landing-page app (pnpm, Drizzle, Postgres, Node 20).
- `/workspace/gc-programs`: Indigenous Guardianship Program partner materials, workflows, and research.
- `/workspace/gc-scripts-hub`: Windmill Python scripts and connectors (requires Python 3.11 and tox; these are intentionally not part of the initial workspace baseline).

Before inspecting or editing a project, read the `AGENTS.md` or `CONTRIBUTING.md` in that project's root and follow it in addition to this file. Project guidance takes precedence for files within that project.

## Databases

- Development Postgres runs as the `db` Compose service: host `db`, port `5432`, user `postgres`, password `postgres`. Explorer uses `guardianconnector` for persistent configuration and internal tables (including incidents), and `warehouse` for replaceable seeded development data. The `NUXT_DB_*`, `NUXT_CONFIG_DATABASE`, and `NUXT_DATABASE` variables are already set for this split.
- Test databases live on the same `db` server: `test_warehouse` (seeded from `gc-explorer/tests/db-seed`) and `guardianconnector_test` (created empty; Playwright globalSetup seeds it). Never point tests at either development database.

## gc-home file storage

- `/srv/datalake` is a writable, persistent Compose volume (`gc-workspace-datalake`) for fake QA files, separate from `/workspace` and Postgres. Recreate the devcontainer to attach it; do not delete volumes.
- Inside the container, run `cd /workspace/gc-home` and `NUXT_FILES_ROOT=/srv/datalake NUXT_PUBLIC_AUTH_STRATEGY=none pnpm dev --host 0.0.0.0 --port 3000`. The workspace already supplies the database settings. Open `http://localhost:3000/files`; stop Explorer first if it is using port 3000. Use no-auth mode only for local QA.

Keep changes scoped to the repository responsible for the behavior. Check Git status and run validation separately in every repository you modify. Do not assume commands run from `/workspace` apply across repositories, and never commit generated files, dependencies, secrets, or local environment files.
