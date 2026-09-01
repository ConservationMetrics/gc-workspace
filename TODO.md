# TODO — cross-repo work to remove host-Docker boundaries

Tracked work in other repositories (out of scope for edits from this repo, by
agreement) that would let more of the stack run entirely inside the workspace.

## gc-scripts-hub

- [ ] **Pending PRs**: replace the `gcp-storage-emulator` Docker dependency in
      `tox.ini` (`alerts` env) with a non-Docker substitute. Once merged, those
      tox environments run fully inside the workspace.
- [ ] Audit remaining `docker =` entries in `tox.ini` for the same treatment.

## gc-explorer

- [ ] PR: make the Playwright E2E stack env-configurable so it can run without
      Docker. Specifically:
      - DB host/port/user/password from env (e.g. `NUXT_TEST_DB_*`) instead of
        the hardcoded `database` service and `127.0.0.1:5433`.
      - DB *names* from env too, including the config DB that `globalSetup`
        hardcodes as `guardianconnector`. The workspace exposes it as
        `NUXT_TEST_CONFIG_DATABASE=guardianconnector_test`; it must remain
        distinct from the dev `guardianconnector` database, or E2E fixture
        seeding will clobber dev data on the now-shared `db` server.
      - A `webServer` mode that boots the Nuxt dev/prod server directly instead
        of pulling the prebuilt backend image.
      The workspace `db` service already hosts the stack's databases
      (`test_warehouse` seeded from `tests/db-seed`, plus an empty
      `guardianconnector_test`), so only the config surface is missing.
- [ ] PR: unify `docker-compose.tests.yml` on postgres 17 to match the
      workspace `db` service (it currently pins postgres 16 with a different
      user), so the host stack and the workspace test databases stay
      byte-compatible.
- [ ] Consider moving test-database seeding into a repo-owned
      `script/seed-test-db` so `gc-workspace/scripts/seed-testdb` can delegate
      instead of duplicating the initdb.d behavior.

## gc-docs

- [ ] PR: delete the duplicate `package-lock.json`; `pnpm-lock.yaml` is
      authoritative (consistent with gc-explorer and gc-landing-page).

## gc-workspace

- [ ] After the gc-explorer PRs land, update the explorer-dev-loop skill and
      the workspace AGENTS.md to allow E2E runs inside the workspace.
