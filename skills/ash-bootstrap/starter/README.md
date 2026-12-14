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

- `mix precommit`: the gate (compile, format, credo, security audits, client lint and types,
  vitest, tests). Green gate means done.
- `bin/verify`: the gate, the prod build, the release booted against a scratch database until
  `/health` answers 200; `bin/verify --docker` adds the image build.
- `node bin/shot.mjs <path> out.png`: a screenshot of a page.

Working copies (rift, git worktree) get their own ports and databases through `.rift.toml`
and `bin/rift-db`; without rift both are inert.
