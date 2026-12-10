# Guardian Connector Workspace

This directory is a multi-repository development workspace. Each project is an independent Git repository with its own dependencies, conventions, and validation commands:

- `/workspace/gc-deploy`: deployment and infrastructure configuration (Auth0, Azure, CapRover, warehouse).
- `/workspace/gc-docs`: Docusaurus documentation site (pnpm).
- `/workspace/gc-explorer`: Nuxt app exploring Guardian Connector data views (pnpm, Drizzle, Postgres, Vitest, Playwright).
- `/workspace/gc-landing-page`: Nuxt landing-page app (pnpm, Drizzle, Postgres, Node 20).
- `/workspace/gc-scripts-hub`: Windmill Python scripts and connectors (requires Python 3.11 and tox; these are intentionally not part of the initial workspace baseline).
- `/workspace/gc-workspace`: The repo that defines this containerized workspace bootstrap, plus AGENTS.md and skills files.

Before inspecting or editing a project, read the `AGENTS.md` in that project's root and follow it in addition to this file. Project guidance takes precedence for files within that project.

The CONTRIBUTING.md and CONTRIBUTING_LLM_GUIDELINES.md files in each repo are for humans, NOT for agent consumption, please avoid reading them.

Never install a new third party dependency to a package without explicit permission from the user.

## Databases

- Development Postgres runs as the `db` Compose service: host `db`, port `5432`, user `postgres`, password `postgres`. Explorer uses `guardianconnector` for persistent configuration and internal tables (including incidents), and `warehouse` for local development data (empty on first creation).
- Test databases live on the same `db` server: `test_warehouse` (Playwright specs create their own tables and views) and `guardianconnector_test` (the separate test config database). Never point tests at either development database.
