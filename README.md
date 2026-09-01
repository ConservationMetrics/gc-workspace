# GC Workspace

All-in-one dev environment for the Guardian Connector projects, powered by `devcontainer.json` and Docker.

🔑 Secure container to run an agent (no `docker.sock` access, no Docker-in-Docker, no ssh keys on disk)
👨‍💻 Work across five application repositories, cloned and persisted inside the named Docker volume `gc-workspace-data`
🛠️ Installs shared dev tools (Node 22, pnpm, Python 3.11, tox, uv, postgres client, Playwright browser libs, opencode)
⚙️ Bootstraps shared agent guidance, Zed defaults, and reusable agent skills from one place instead of per-repo

## Host prerequisites

- [ ] Docker with Compose v2
- [ ] A devcontainer-capable editor or CLI (Zed, VSCode, or `devcontainer` CLI)
- [ ] 1Password desktop with its SSH agent enabled, or another ssh agent (forwarded by your devcontainer tooling)

## Quickstart

1. On the host machine, create `.env` from `.env.example` and fill in the Git-signing values. The `workspace` service loads this file directly, so it is also where per-developer repository overrides belong.
2. Start or recreate the workspace from a host checkout of this repository:
   ```sh
   cd ./gc-workspace
   devcontainer up --workspace-folder . --rebuild
   ```
   (or use your editor's devcontainer support: Zed's `dev container: open`, VSCode's Dev Containers extension)
3. On first creation, the bootstrap command runs automatically. To retry or run it manually from inside the workspace:
   ```sh
   /usr/local/bin/gc-workspace-bootstrap
   ```

## How it works

`compose.yml` defines two services:

- `workspace`: the non-root `dev` container editors and agents work in, at `/workspace`.
- `db`: Postgres 17 hosting both the dev database (`guardianconnector`, pre-wired to `gc-explorer` and `gc-landing-page` through `NUXT_DB_*` variables) and the gc-explorer test databases (`test_warehouse` + `guardianconnector_test`), seeded by `scripts/seed-testdb`.

Your devcontainer tooling finds `.devcontainer/devcontainer.json`, starts the services, and connects the editor to the `dev` user. Bootstrap (`postCreateCommand`) then:

1. Installs root agent guidance, Zed defaults, and shared agent skills when absent.
2. Waits up to 30 seconds for the forwarded SSH agent.
3. Clones `gc-deploy`, `gc-docs`, `gc-explorer`, `gc-landing-page`, and `gc-scripts-hub` if each path is absent. Standard repositories default to `git@github.com:ConservationMetrics/<name>.git`; use a `GC_<NAME>_REPOSITORY` value in `.env` only for a fork or alternate source.
4. Waits for the database.
5. Runs per-repo setup once: a repo-owned `script/setup-dev` if present, otherwise dependency installation driven by the lockfile (`pnpm` or `npm`), otherwise skipped.
6. Seeds the gc-explorer test databases on `db` from `gc-explorer/tests/db-seed`.
7. Writes success markers below `/workspace/.workspace`.

Existing checkout paths are never recloned or reset. A setup marker is written only after its setup succeeds, so failures retry when bootstrap runs again. Successful setup and seeding do not rerun on reconnect or container restart. Installed root files (`AGENTS.md`, `.zed/settings.json`, `.agents/skills/*`) are left unchanged so they can be customized.

## Repositories and databases

| Path | Stack |
| --- | --- |
| `/workspace/gc-deploy` | deployment configuration |
| `/workspace/gc-docs` | Docusaurus docs site |
| `/workspace/gc-explorer` | Nuxt explorer app (Drizzle, Postgres) |
| `/workspace/gc-landing-page` | Nuxt landing page (Drizzle, Postgres) |
| `/workspace/gc-scripts-hub` | Windmill Python connectors (tox, pytest) |

- Dev database: `db:5432`, `postgres`/`postgres`, database `guardianconnector`.
- Test databases (same server, logical isolation): `test_warehouse` (seeded from `gc-explorer/tests/db-seed`) and `guardianconnector_test` (empty; Playwright globalSetup seeds it). The test config DB name is deliberately distinct from the dev `guardianconnector` database so E2E fixture seeding cannot clobber dev data.

## Daily development

Application processes remain manual and can run concurrently:

```sh
cd /workspace/gc-explorer && pnpm dev --host 0.0.0.0       # localhost:3000
cd /workspace/gc-landing-page && pnpm dev --host 0.0.0.0   # binds 8080 -> localhost:8080
cd /workspace/gc-docs && pnpm start --port 3001 --host 0.0.0.0  # localhost:3001
cd /workspace/gc-explorer && pnpm test:unit
cd /workspace/gc-scripts-hub && tox -e kobotoolbox_responses
```

Dev servers must bind `0.0.0.0`, not loopback, for the published ports to work.

## Updating workspace infrastructure

This repository is not cloned into `/workspace`. Make image, Compose, and bootstrap changes from a **host** checkout, then rebuild the workspace (`devcontainer up --rebuild` or your editor's equivalent); the container deliberately has no Docker access.

## SSH commit signing

Authentication works from the forwarded agent without private key files. For commit signing, choose the exact public key returned by `ssh-add -L` and set it in `.env` as one quoted line:

```dotenv
GIT_USER_NAME='Your Name'
GIT_USER_EMAIL='you@example.com'
GIT_SIGNING_KEY='ssh-ed25519 AAAAC3... 1Password key label'
```

Bootstrap validates that public key and configures container-side Git with `gpg.format=ssh`, `user.signingkey=$HOME/.ssh/signing-key.pub`, and `commit.gpgsign=true`. The public key file identifies the agent-held key; it contains no private key.

### Repository overrides

The `.env` file is loaded only into the `workspace` service. Use it for developer-specific configuration without adding Compose mappings. For example, to clone a fork while leaving all other repositories at their standard defaults:

```dotenv
GC_EXPLORER_REPOSITORY='git@github.com:your-account/gc-explorer.git'
```

## Persistence and reset

Named volumes have explicit names:

- `gc-workspace-data` stores Git clones, agent skills, and setup markers.
- `gc-workspace-dev-home` stores developer configuration and caches.
- `gc-workspace-postgres` stores dev and test database state.

Recreating the containers (`devcontainer up --rebuild` or equivalent) preserves these volumes, so Git working trees and uncommitted changes persist. For a full reset, stop the Compose project and delete the volumes from the host:

```sh
docker volume rm \
  gc-workspace-data \
  gc-workspace-dev-home \
  gc-workspace-postgres
```

This permanently deletes all clones, unpushed work, database data, and workspace home state. Removing a marker under `/workspace/.workspace` and rerunning bootstrap reruns just that step.

## Security and responsibility boundaries

Docker is the accepted isolation boundary. The workspace receives the two Docker-managed volumes mounted at `/workspace` and `/home/dev`, outbound network access, application environment values, and the single forwarded SSH-agent socket. It receives no Docker socket/client, privileged mode, host source tree, host home, host `.ssh`, or broad host filesystem mount.

Consequences of no Docker access inside the workspace:

- `gc-explorer` Playwright E2E (`docker-compose.tests.yml`) runs from the host until the env-configurable mode tracked in `TODO.md` lands; unit tests run inside.
- `gc-scripts-hub` tox environments using `docker =` services run on the host until the pending gc-scripts-hub PRs land.

This repository owns only workstation tooling and the shared `db` service. Repository-specific dependencies, migrations, seeds, and generated artifacts remain repository-owned, and nothing inside the workspace invokes Docker Compose in any repository.

The v1 implementation intentionally does not add VM/rootless isolation, Docker-in-Docker, Docker socket access, parallel workspace orchestration, worktrees, credential brokering, egress controls, automatic app process startup, snapshots, or dynamic repositories.
