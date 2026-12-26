# Bootstrap handoff

This file records how the project was created. It is written once, in B5, and does not change
after that. It is not a log: a feature's verification goes into its commit message, what it
uncovered into `docs/product/` or the code. The work is in `docs/product/features/`; the open
questions and the agent decisions waiting for the owner are in `docs/product/questions.md`.

## Paths and revisions

- Origin: source path and revision | new product
- Target path:
- Target revision (the bootstrap commit; this file lands in the next one):

## Toolchain

- Elixir/OTP, mix, node, npm, git versions:
- Docker available: yes/no
- PostgreSQL server used:
- Verification steps blocked by missing tools:

## Selected target stack

Installed packages and the `docs/product/` file and section each one serves.

## Exact bootstrap command

```bash
# exact command used
```

## Setup performed

Authentication providers, integrations, runtime variables, generated
configuration, frontend setup. Each deviation in `docs/product/architecture.md`,
"Deviations", with the bootstrap steps it replaced.

## Installation obstacles

Anything that did not install or compile on the first attempt: the symptom, the
package versions involved, and what resolved it. Known defects that reproduced
are listed by name. Empty is a valid answer.

## Deployment

- Runtime profile per `docs/product/architecture.md`, "Runtime and deployment" (Swarm, Kubernetes, native):
- Artefact written (`deploy/stack.yml` + `Makefile`, the cluster's manifests, or the runtime's own unit):
- Image workflow: `.github/workflows/image.yml`, or `not applicable` (native):
- Registry and image name, or `not applicable`:
- Required runtime variables:
- Nothing has been deployed by the bootstrap.

## Project instructions, skills and harness

- `CLAUDE.md` written from the template; glossary terms carried from `docs/product/README.md`, "Glossary":
- Composed project skills and the packages contributing to each:
- Skill reminder hook in `.claude/settings.json`:
- Harness parts installed, or skipped with the deviation in `docs/product/architecture.md` that removes them:

## Verification

Each check gets a verdict: **passed**, **failed**, or **not verified** with the
reason. A skipped check is not verified. The image rows apply to the Swarm and
Kubernetes profiles; a native runtime replaces them with its own boot check. An
image row that fails on the network reads `not verified: network` with the
failing line, and the image workflow is its check once the repository has a remote.

| Check | Command | Verdict |
| --- | --- | --- |
| Dependency fetch | `mix deps.get` | |
| Compilation | `mix compile --warnings-as-errors` and `MIX_ENV=prod mix compile --warnings-as-errors` | |
| Formatting | `mix format` then `mix format --check-formatted` | |
| Database creation and migrations | `mix ash.setup` | |
| Production asset build | `MIX_ENV=prod mix assets.build` | |
| Generated tests | `mix assets.build && mix test` | |
| Contract catches drift | `mix compile` writes `assets/vue/contract.json`; an undeclared prop on a `<.vue>` tag fails it; `mix test` prints the coverage line | |
| Client type check catches errors | `npx vue-tsc --noEmit` passes, fails on a planted type error | |
| Client tests | `npx vitest run` | |
| Client lint catches errors | `npm run lint:all` passes, fails on each planted mistake in B3 | |
| Architecture checks catch errors | `mix credo --strict` and `mix compile --warnings-as-errors` pass, fail on each planted mistake in B3 | |
| The gate | `mix precommit` (every check); `bin/gate --dry` lists the ones a change calls for | |
| Screenshots | `node bin/shot.mjs / out.png`, and `--as <name>` with authentication | |
| The walk | `bin/walk` with the server running: nothing to mend | |
| Development server boot | `mix phx.server`; `curl` on `/` and `/health` | |
| Release files | in the starter: `rel/`, and `Dockerfile` unless the runtime is native | |
| OTP release build | `MIX_ENV=prod mix release` | |
| Docker image build (image) | `docker build -t <app>:bootstrap .` | |
| Release migrations from the image (image) | `docker run ... <app>:bootstrap /app/bin/migrate` | |
| Container boot and `/health` (image) | `docker run -d ...`; `curl` on `/health` | |
| Image workflow is valid (image) | `.github/workflows/image.yml` parses; its `env` carries every variable `runtime.exs` requires | |
| Release boot under the product's runtime (other) | the unit or command from `architecture.md`, "Runtime and deployment"; `curl` on `/health` | |
| LAN reachability (a `ui.md` client on another device) | `curl` on `/health` from the host's LAN address | |
| Client compatibility (a `ui.md` client with a constrained browser) | the bundle target and stylesheet checked against the client per `architecture.md`, "Deviations" | |
| `.env.example` and startup documentation | | |

## Agent decisions to confirm

Defaults the bootstrap took without the owner, each a `kind: decision-to-confirm` entry in
`docs/product/questions.md` (a default that changes how the code is built also has
`docs/product/decisions/NNNN-<slug>.md`, `status: proposed`). The owner confirms or reverses
each there; a reversed one becomes a feature in `docs/product/features/`.

```text
- Q-<slug>: <decision> — instead of: <the alternative>
```

## Open questions at bootstrap

The blocking questions and owner actions open when the bootstrap ended, by id; their state is
kept in `docs/product/questions.md`, not here.

```text
- Q-<slug> — blocks: <feature id, or "nothing yet">
- Q-<slug> (owner action: <what to obtain or do outside the repo>) — blocks: <feature id>
```

## Continuing from here

The first feature: `<id>` in `docs/product/features/<area>.yml`.

Start a new Claude Code session from this repository root, so the generated
project instructions and skills load as context, and run:

```text
/next-slice
```

It takes the next `planned` feature from `docs/product/features/`, implements it end
to end in its own copy, verifies it, and merges it. Name one with `/next-slice <id>`; a
request outside `docs/product/` becomes a feature the same way. `/next-slice` with a
list of remarks runs them as a batch; `review` and `acceptance` run the review and
the acceptance against `docs/product/`.

The first person, with authentication: `<the command that add-login printed for a release>`.

Dev login, with authentication: while `mix phx.server` runs, open
`http://localhost:<PORT>/dev/login/<name>` to see any screen as that user.
