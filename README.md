# gc-workspace

Containerized dev environment for you or your agents to work on Guardian Connector. Powered by Microsoft's open [devcontainer.json specification](https://containers.dev/).

With one command, you can spin up a container that bootstraps itself with Guardian Connector repositories, AGENTS.md, agent skills, and a postgres service for running tests and local development.

## Why

The goal is to provide an isolated container to safely run an agent in YOLO mode.

Benefits:

- No `sudo`, no `docker.sock` access, no access tokens nor ssh keys inside the workspace.
- Easily reproduce a fresh workspace on any new machine.
- A space for us to share `SKILL.md` files and a standard `AGENTS.md`.

## Important note on security

This workspace is still not as secure as a virtual machine. A vulnerability could let a rogue agent or malware escape the container and access your host.

- Don't use this workspace to run untrusted prompts (for example, from a Slack bot or multiplayer agent) unless you've deployed it on a secure host.
- Keep private SSH keys in a secure SSH agent such as OpenSSH `ssh-agent` or [1Password](https://www.1password.dev/ssh/get-started). Don't put them in plaintext on your host machine.

## Quickstart

### Requirements

- [ ] Docker with Compose v2.
- [ ] A devcontainer-capable editor (Zed or VS Code), the [Dev Container CLI](https://github.com/devcontainers/cli), or both.
- [ ] A host SSH agent, such as OpenSSH `ssh-agent` or the [1Password SSH agent](https://www.1password.dev/ssh/get-started).
- [ ] Make sure `SSH_AUTH_SOCK` is exported in the environment that launches the devcontainer and that `ssh-add -l` lists a key registered with GitHub. If you use OpenSSH and your key isn't listed, run `ssh-add ~/.ssh/id_ed25519` (or use your key's actual path). A usable key is required to clone the repositories over SSH into your new workspace.

  > [!TIP]
  >
  > Run:
  >
  > ```bash
  > echo "SSH_AUTH_SOCK=$SSH_AUTH_SOCK"; ssh-add -l; ssh -T -o BatchMode=yes -o ConnectTimeout=10 git@github.com 2>&1 | head -2
  > ```
  >
  > to verify your `SSH_AUTH_SOCK` is exported and that you've successfully authenticated with GitHub.

### Setup

1. Clone this repo, copy `.env.example` to `.env` on the host, and configure your Git identity and optional public signing key.

   ```sh
   GIT_USER_NAME=YourName
   # Github email alias is strongly recommended, since this will be publically visible.
   GIT_USER_EMAIL=12346+Username@users.noreply.github.com
   # Commit signing is recommended - list keys with `ssh-add -l`
   GIT_SIGNING_KEY='ssh-ed25519 AAAA123...abcd SSH Key'
   ```

2. Start or recreate the workspace from a host checkout of this repository:

   **CLI:**

   ```sh
   cd ./gc-workspace
   devcontainer up
   ```

   **Editor:** Use your editor's command to open the repository in a devcontainer.

3. **Optional:** Connect to the workspace from your terminal:

   ```sh
   devcontainer exec bash
   ```

## How it works

- `Dockerfile` defines the workspace image and development tools.
- `.devcontainer/devcontainer.json` configures SSH forwarding and the post-create bootstrap command.
- `compose.yml` defines two services: `workspace` and `db`.

`workspace` is where editors and agents do work. `db` is a sidecar for running tests or for serving your applications with seeded data.

Bootstrap uses your SSH agent to clone missing public Guardian Connector repositories into the workspace.

Compose passes the host `.env` into the container and supplies the shared Postgres defaults. Put app-specific settings in each repository's `.env` under `/workspace`.

Bootstrap creates missing Explorer databases without importing a shared fixture. The development `warehouse` starts empty for local data, and Playwright specs create the warehouse tables and views they need in `test_warehouse`, separate from the `guardianconnector_test` config database. Existing databases are preserved.

The named Docker volumes persist when you recreate the container. **Do not use `docker compose down -v` unless you intend to delete them.**

## Persistence and reset

Named volumes have explicit names:

- `gc-workspace-data` stores Git clones and agent skills.
- `gc-workspace-dev-home` stores developer configuration, credentials, and caches so user-installed tooling and its settings survive container recreation.
- `gc-workspace-postgres` stores dev and test database state.
- `gc-workspace-datalake` stores local file browser QA data separately from the Git clones and databases.

### Datalake storage (optional)

The workspace mounts a Docker volume at `/srv/datalake` for local file browser QA. You can create fixture files there from inside the workspace.

```sh
mkdir -p /srv/datalake/qa
( set -C; printf 'site,count\nExample,3\n' > /srv/datalake/qa/example.csv )
```

## Updating your workspace

As we commit updates to files in the gc-workspace repo (e.g. AGENTS.md, skills, scripts, etc.), you will want to re-run the bootstrap process bring your workspace up to date.

1. Pull the latest `main` in the host checkout (i.e. your machine, outside the devcontainer workspace).
2. Run `devcontainer up --remove-existing-container` in the host checkout.

## Contributing to the workspace itself

If you edit `gc-workspace` from inside the devcontainer, sync those changes to your host checkout before recreating the container:

1. `git push` your commits to the `gc-workspace` remote repo and `pull` to your host checkout.
2. `devcontainer up --remove-existing-container`
