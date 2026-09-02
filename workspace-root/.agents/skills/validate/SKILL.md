---
name: scripts-hub-connectors
description: Develop and test Windmill connector scripts in gc-scripts-hub — tox environments, lock files, and conventions for adding a new connector.
---

# gc-scripts-hub connectors

Work in `/workspace/gc-scripts-hub`. It requires Python 3.11; tox manages
per-connector virtual environments. The initial workspace image deliberately
does not bundle that toolchain, so provision it only after the repository's own
guidance confirms the requirement.

## Layout

- `f/connectors/<name>/` — one directory per connector script, each with a
  `<script>.script.lock` pinning its dependencies.
- `f/connectors/<name>/tests/` — pytest suites (`requirements-test.txt` for
  test-only deps).
- `tox.ini` — declares one environment per connector plus shared ones
  (`common_logic`, `metrics`, ...).

## Running tests

Run only the environment for the connector you touched:

```sh
tox -e kobotoolbox_responses
tox -e alerts -- f/connectors/alerts   # pass pytest args through
```

First runs are slow (dependency installation per env). Environments whose
`tox.ini` config uses `docker =` cannot run inside this workspace until the
pending gc-scripts-hub PRs replacing those services land; check `tox.ini` for
the connector in question.

## Conventions

- Read `CONTRIBUTING.md` and `CONTRIBUTING_LLM_GUIDELINES.md` first; they take
  precedence over this skill.
- Every script needs a sibling `<script>.script.lock`; keep it in sync with
  imports.
- New connectors need a `[testenv:<name>]` entry in `tox.ini` and inclusion in
  `env_list`.
- `wmill.yaml` controls sync inclusion; scripts must stay under `f/` to be
  pushed by `bin/push.sh`.
- Never commit secrets or local Windmill credentials; use workspace `.env`
  files outside the repos.
