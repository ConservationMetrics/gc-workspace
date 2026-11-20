# gc-workspace

Containerized dev environment for the Guardian Connector projects, powered by Microsoft's open [devcontainer.json specification](https://containers.dev/)

## Why
The goal is to provide an isolated container to safely run an agent in YOLO mode (no `docker.sock` access).

- Easy and reproducible workspace on any new machine
- Encourage the team to share similar workspace and tooling
- Keep private keys and .env files on the host, not accessible to an agent or supply-chain attack
- Reduce the splash radius of a supply-chain attack
- Discourage version drift between repos and developers
- Encourage sharing of SKILL.md files, editor and agent configs, useful tools, and a root AGENT.md

## Quickstart

1. **Requirements**
    - [ ] Docker with Compose v2
    - [ ] A devcontainer-capable editor (Zed, VSCode), OR a devcontainer CLI (`devcontainer`, `devsy`)  
    - [ ] An ssh agent on your host machine, exposed through `SSH_AUTH_SOCK`, e.g. 1password's ssh agent.  
        *Note: this helps us avoid the need to expose gh auth keys, PATs, etc.*

2. On the host machine, create `.env` from `.env.example` to configure your git profile / signing key.

    ```sh
    GIT_USER_NAME='Your Name'
    GIT_USER_EMAIL='you@example.com'
    GIT_SIGNING_KEY='ssh-ed25519 AAAAC3... 1Password key label'
    ```

3. Start or recreate the workspace from a host checkout of this repository:

    **Option A)** with CLI:
      ```sh
      cd ./gc-workspace
      devcontainer up
      ```

    **Option B)** use VSCode/Zed editor command (`projects: open dev container`)
   
4. [optional] Connect to the workspace via terminal

    ```sh
    docker compose exec workspace bash
    ```

## How it works

- Dockerfile defines the workspace image and development tools.  
- Devcontainer.json defines `postCreateCommand` and SSH forwarding configuration.  
- A `compose.yml` defines two services: `workspace` and `db`

`workspace` is where editors and agents do work and access the filesystem. `db` is a sidecar for running tests or for serving your applications with seeded data.

In the postcreate bootstrap command, `gc-` projects are cloned into the workspace (using your ssh agent) and the repos are persisted inside a named Docker volume `gc-workspace-data`. The volume is persisted on your host machine so you can reset the workspace without losing your work.

Your devcontainer tooling finds `.devcontainer/devcontainer.json`, starts the services, and connects the editor to the `developer` linux user. It also invokes a bootstrap script we've defined, via `postCreateCommand`.

### Global npm packages

The image configures npm's global prefix as `/home/developer/.npm-global`, which is writable by the `developer` user. This lets you install tools such as Windmill without root access:

```sh
npm install --global windmill-cli
```

If the workspace container was created before this setting was added, rebuild and recreate it from the host checkout so the updated Dockerfile is used:

```sh
devcontainer up --remove-existing-container --build-no-cache
```

## Repositories and databases

| Path | Stack |
| --- | --- |
| `/workspace/gc-deploy` | deployment configuration |
| `/workspace/gc-docs` | Docusaurus docs site |
| `/workspace/gc-explorer` | Nuxt explorer app (Drizzle, Postgres) |
| `/workspace/gc-landing-page` | Nuxt landing page (Drizzle, Postgres) |
| `/workspace/gc-scripts-hub` | Windmill Python connectors (requires Python 3.11 and tox) |

- Explorer config database: `guardianconnector` on `db:5432` (`postgres`/`postgres`). It persists Explorer configuration and internal tables, including user-created incident collections.
- Explorer development warehouse: `warehouse` on the same server. Bootstrap creates and seeds it from `gc-explorer/tests/db-seed/warehouse.sql` only when it is absent, so imported or edited development data is preserved.
- Test databases (same server, logical isolation): `test_warehouse` (seeded from `gc-explorer/tests/db-seed`) and `guardianconnector_test` (empty; Playwright globalSetup seeds it). They remain separate from both development databases so E2E fixture seeding cannot clobber dev data.

## gc-home file browser QA

Rebuild and reopen the devcontainer from this host checkout to attach the new `gc-workspace-datalake` volume at `/srv/datalake`. Use your editor's rebuild command or `devcontainer up --remove-existing-container` from the host. Do **not** delete the Compose volumes. No changes to the workspace `.env` are needed: Compose already provides the Postgres settings.

Set these once in `/workspace/gc-home/.env`, keeping any other settings already in that file:

```dotenv
NUXT_FILES_ROOT=/srv/datalake
NUXT_PUBLIC_AUTH_STRATEGY=none
NUXT_HOST=0.0.0.0
NUXT_PORT=3000
```

Inside the devcontainer, create a sample file without overwriting an existing fixture, then start `gc-home`:

```sh
mkdir -p /srv/datalake/qa
( set -C; printf 'site,count\nExample,3\n' > /srv/datalake/qa/example.csv )
cd /workspace/gc-home
pnpm install --frozen-lockfile
pnpm run dev
```

Open [localhost:3000/files](http://localhost:3000/files). Port 3000 is already published on host loopback; stop Explorer first if it is using that port. Keep no-auth mode local and put only fake data in this QA volume.

Bootstrap preserves an existing `/workspace/AGENTS.md`. If you already have one, merge the new repo entries and storage notes from [the workspace template](workspace-root/AGENTS.md) rather than replacing your local customizations.

## Updating workspace infrastructure

This repository is not cloned into the resulting `/workspace`. Make image, Compose, and bootstrap changes from a **host** machine, then recreate the workspace (`devcontainer up --remove-existing-container` or your editor's equivalent. The container deliberately has no Docker access.

### Repository overrides

The `.env` file is loaded only into the `workspace` service. Use it for developer-specific configuration without adding Compose mappings. For example, to clone a fork while leaving all other repositories at their standard defaults:

```sh
GC_EXPLORER_REPOSITORY='git@github.com:your-account/gc-explorer.git'
```

## Persistence and reset

Named volumes have explicit names:

- `gc-workspace-data` stores Git clones, agent skills, and test-database seed markers.
- `gc-workspace-dev-home` stores developer configuration, credentials, and caches so user-installed tooling and its settings survive container recreation.
- `gc-workspace-postgres` stores dev and test database state.
- `gc-workspace-datalake` stores `gc-home` file browser QA data separately from the Git clones and databases.

Recreating the containers (`devcontainer up --remove-existing-container` or equivalent) preserves these volumes, so Git working trees and uncommitted changes persist. Add `--build-no-cache` when Docker's layer cache must also be discarded. For a full reset, stop the Compose project and delete the volumes from the host:

```sh
# Danger, stops workspace and deletes the containers volumes
# This is destructive
docker compose down -v
```

To replace only the Explorer development warehouse with its fixture data, run from the host:

```sh
docker compose exec workspace gc-workspace-seed-dev-warehouse --reset
```

This drops and recreates only the literal `warehouse` database; it preserves Explorer configuration and incident collections in `guardianconnector` and leaves the E2E databases untouched.

To rerun test-database bootstrap seeding, you can remove its idempotency marker under `/workspace/.workspace`.
