# Guardian Connector Workspace

This directory is a multi-repository development workspace. Each project is an independent Git repository with its own dependencies, conventions, and validation commands:

- `/workspace/gc-deploy`: deployment and infrastructure configuration (Auth0, Azure, CapRover, warehouse).
- `/workspace/gc-docs`: Docusaurus documentation site (pnpm).
- `/workspace/gc-explorer`: Nuxt app exploring Guardian Connector data views (pnpm, Drizzle, Postgres, Vitest, Playwright).
- `/workspace/gc-forge`: CMI infrastructure and operations tooling for managed Guardian Connector deployments.
- `/workspace/gc-home`: central Nuxt app for accessing Guardian Connector apps and browsing shared files (replaces `gc-landing-page`).
- `/workspace/gc-landing-page`: Nuxt landing-page app (pnpm, Drizzle, Postgres, Node 20).
- `/workspace/gc-programs`: Indigenous Guardianship Program partner materials, workflows, and research.
- `/workspace/gc-scripts-hub`: Windmill Python scripts and connectors (requires Python 3.11 and tox; these are intentionally not part of the initial workspace baseline).
- `/workspace/gc-workspace`: The repo that defines this containerized workspace bootstrap, plus AGENTS.md and skills files.

Before inspecting or editing a project, read the `AGENTS.md` in that project's root and follow it in addition to this file. Project guidance takes precedence for files within that project.

The CONTRIBUTING.md and CONTRIBUTING_LLM_GUIDELINES.md files in each repo are for humans, NOT for agent consumption, please avoid reading them.

Never install a new third party dependency to a package without explicit permission from the user.

## Databases

- Development Postgres runs as the `db` Compose service: host `db`, port `5432`, user `postgres`, password `postgres`. Explorer uses `guardianconnector` for persistent configuration and internal tables (including incidents), and `warehouse` for replaceable seeded development data.
- Test databases live on the same `db` server: `test_warehouse` (seeded from `gc-explorer/tests/db-seed`) and `guardianconnector_test` (created empty; Playwright globalSetup seeds it). Never point tests at either development database.
