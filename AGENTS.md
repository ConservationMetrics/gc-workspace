# GC Workspace

This repository owns the development container and shared workspace infrastructure for the Guardian Connector projects. It does not own application behavior.

## Layout

- `compose.yml` defines the `workspace` and `db` services; `db` (Postgres 17) hosts both the dev database and the gc-explorer test databases.
- `Dockerfile` builds the non-root development image (Node 22, Python 3.11, pnpm, tox, uv, agent CLIs).
- `.devcontainer/devcontainer.json` connects devcontainer-capable editors (Zed, VSCode) to the `workspace` service.
- `scripts/bootstrap` clones all repositories, configures Git, waits for databases, runs per-repo setup, and installs workspace defaults.
- `scripts/seed-testdb` seeds the gc-explorer test databases on the `db` service from `gc-explorer/tests/db-seed` over the network.
- `workspace-root` contains defaults copied into `/workspace` only when the destination is absent: root `AGENTS.md`, Zed settings, and shared agent skills under `.agents/skills/`.
- `TODO.md` tracks cross-repository work needed to remove the remaining host-Docker boundaries.

## Guidelines

- Preserve bootstrap idempotency. Never reset, replace, pull, or modify an existing project checkout automatically.
- Keep repository setup inside each project's setup script; bootstrap should orchestrate rather than duplicate project logic.
- Treat files in `workspace-root` as non-destructive defaults and preserve user customization in the persistent workspace volume.
- Keep the container unprivileged. Do not mount the Docker socket, host home, private keys, or broad host filesystem paths.
- Keep secrets in `.env`, never in Compose defaults, images, templates, logs, or tracked files.
- Remember that Compose environment variables persist for the whole shell. Do not set tool-specific modes globally when the tool can choose its own mode.

## Verification

- Run `bash -n scripts/bootstrap scripts/seed-testdb` after changing shell logic.
- Run `docker compose config` after changing Compose configuration when Docker is available.
- Rebuild or recreate the workspace (`devcontainer up --rebuild` or your editor's equivalent, from a host checkout) when changing the image, Compose environment, or bundled defaults.
