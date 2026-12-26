# AppTemplate

A Phoenix + Ash + LiveVue application: every screen is a Vue component in `assets/vue`
hosted by a LiveView, product state goes through Ash actions. Rules for agents and people
are in `CLAUDE.md` (`AGENTS.md` links to it).

## Setup

- Toolchain: `mise install` gives the versions in `mise.toml` (Erlang, Elixir, Node); the
  `Dockerfile` builds with the same ones.
- PostgreSQL on `localhost:5432`, user and password `postgres` (`config/dev.exs`), for
  example `docker run -d --name pg -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust postgres`.
- `mix setup`: deps, npm packages, the database, assets.

## Run

`mix phx.server`, then the URL it prints. `PORT` and `VITE_PORT` move it, so a second copy
runs beside the first. With up installed: `up dev` (`.up.toml`).

## Check

- `bin/gate`: the checks a change can break, side by side; `--dry` says which and why.
- `mix precommit`: every check (compile, format, credo, security audits, client lint and types,
  vitest, tests), once before a merge. Green gate means done.
- `bin/verify`: the gate, the prod build, the release booted against a scratch database until
  `/health` answers 200; `bin/verify --docker` adds the image build.
- `bin/walk`, with the server running: every page and sample in a browser, by size and theme (`docs/ui.md`).
- `node bin/shot.mjs <path> out.png`: a screenshot of a page.
- `/dev/ui`: the parts of the design kit and every screen on its sample (`docs/ui.md`).

A `git worktree` becomes a working copy with `bin/copy`: dependencies, build, free ports in `.env`
and its own databases (`bin/rift-db`). A rift copy gets the same through `.rift.toml`.
