# ash-skills

**A stack where agents write less code, and their mistakes turn the gate red.**

This is how I build products with coding agents: skills that take an idea, or an existing
app, to a Phoenix + Ash + LiveVue project, then grow it one slice at a time. I read the
analysis, the tests and the screens; the agent writes the code, and a single gate,
`mix precommit`, tells both of us when it got something wrong. Works with Claude Code,
Codex and any agent that reads `SKILL.md` skills.

![ash-skills: from an idea to a release, one app instead of a zoo, agent mistakes turn the gate red](docs/readme-hero.png)

## Why Elixir for agents

- **One runtime.** Background jobs (Oban), cron, realtime (PubSub, LiveView) and the web
  app live in one process tree. No Redis, no separate API, no queue workers, no websocket
  server: fewer places for an agent to wire things together wrongly.
- **Ash is declarative.** A resource is the specification: attributes, actions,
  authorization and notifications are data, not code spread across layers.
- **Mistakes surface early.** Compile-time contracts between the server and the Vue
  screens, domain boundaries and project Credo checks turn a class of mistakes red before
  a test runs.
- **Less code per feature.** This is the whole server side of a feature: the table and its
  migration, the actions, who may do what, and a realtime event for the owner's screens.

```elixir
defmodule MyApp.Board.Task do
  use Ash.Resource,
    domain: MyApp.Board,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    notifiers: [Ash.Notifier.PubSub]

  postgres do
    table "tasks"
    repo MyApp.Repo
  end

  attributes do
    uuid_primary_key :id
    attribute :title, :string, allow_nil?: false, public?: true
    attribute :done, :boolean, default: false, public?: true
    timestamps()
  end

  relationships do
    belongs_to :owner, MyApp.Accounts.User, allow_nil?: false
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      accept [:title]
      change relate_actor(:owner)
    end

    update :complete do
      change set_attribute(:done, true)
    end
  end

  policies do
    policy action_type(:create) do
      authorize_if actor_present()
    end

    policy action_type([:read, :update, :destroy]) do
      authorize_if relates_to_actor_via(:owner)
    end
  end

  pub_sub do
    module MyAppWeb.Endpoint
    prefix "tasks"
    publish_all :create, [:owner_id]
    publish_all :update, [:owner_id]
  end
end
```

`mix ash.codegen` writes the migration from it. In a typical stack the same feature is a
model, a migration, a route, a controller, a service, an authorization check and a
websocket event, in separate files that have to agree.

What it costs, honestly:

- **Models know Ash less well than Rails or Next.js.** They invent functions that don't
  exist. The starter carries the Ash, Phoenix and LiveVue usage rules as skills, a hook
  names the one to load when an edit touches a resource or a Vue file, and the compiler rejects what
  is still made up.
- **You still want to read Elixir** well enough to follow a stack trace when production
  breaks. The gate replaces reading every diff, not understanding the system.
- **The gate takes about two minutes.** That is the price of not reviewing every line.

## Quick start

Paste this to your coding agent, on Linux:

```text
Install ash-skills: follow https://github.com/Egorrko/ash-skills/blob/main/INSTALL.md
```

Or run the installer yourself; it is safe to rerun, and rerunning updates the skills:

```bash
curl -fsSL https://raw.githubusercontent.com/Egorrko/ash-skills/main/install.sh | bash
```

It clones the skills to `~/.local/share/ash-skills` and links them into `~/.agents/skills`
and `~/.claude/skills`, installs mise with Erlang, Elixir and Node (precompiled, seconds),
starts PostgreSQL in Docker when none answers on 5432, and compiles the dependencies once
(about four minutes; after that a new project takes about ten seconds). It needs git and
a C compiler. macOS is not supported yet.

Then start a new agent session in an empty workspace and ask for `new-ash-project`
(Claude Code: `/new-ash-project myapp`):

```bash
mkdir -p ~/work/myapp && cd ~/work/myapp
```

## The gate

`mix precommit` runs 20 checks side by side and names every failure in one run; the project
is green from its first commit, and every slice has to keep it green. While a slice is being
written, `bin/gate` looks at the diff and runs only what it can break, and says why.

- **Screens**: [`ash_live_vue`](https://github.com/Egorrko/ash_live_vue): a screen declares
  what it shows and which Ash actions a person may call, with no `handle_event`; a wrong
  declaration fails `mix compile` with its line and the fix.
- **Contract**: [`live_vue_contract`](https://github.com/Egorrko/live_vue_contract)
  checks `<.vue>` tags against `defineProps<T>()` and `pushEvent`/`handle_event`
  against `useLiveEvents<T>()`, at compile time and in tests, with a coverage report.
- **Architecture**: `boundary` between Ash domains, each with an explicit export list;
  Credo project checks: `Repo` and `authorize?: false` only in listed files, each with
  its reason, 600 lines per file, comments that explain in their own words instead of
  pointing at "slice 14".
- **Typed client**: strict TypeScript, `vue-tsc` and vitest.
- **Client lint**: oxlint (plain and type-aware), ESLint for Vue templates and
  accessibility, Stylelint, knip, dependency-cruiser.
- **Design kit**: shadcn-vue parts with a finger's height inside, a look of the product's own
  made from an idea (`bin/font` brings the letters), a lint that
  names the replacement for a class or an element outside the kit, a contrast test, and
  `/dev/ui` with every part and every screen on its sample.
- **Security**: sobelow, `mix hex.audit`, `mix deps.audit`, a CSP with nonces.
- **Several slices at once**: `bin/copy` makes a `git worktree` a working copy in seconds, with
  its own dependencies, ports and databases.
- **Eyes**: Playwright and `bin/shot.mjs` screenshot any page as any user through a
  dev-only login route; a replatform compares each screen with the source's.
- **Instructions**: `CLAUDE.md` (and `AGENTS.md`) with the product glossary, written
  from the analysis.

## How it flows

```
replatform-to-ash  (from a source repo root)  ─┐
                                                ├─→ product/ ─→ ash-bootstrap ─→ project ─→ next-slice, per slice
new-ash-project    (from an empty workspace)  ─┘
```

- `replatform-to-ash` reads an existing app, backend or frontend-only (Supabase, Firebase,
  a third-party API). It first checks the move is feasible (volume, an equivalence oracle,
  libraries with no Elixir counterpart, upstream, maintainers) and proposes a pilot slice
  when it is doubtful. Then it screenshots every screen and writes the analysis: domain
  model, rules with `file:line` evidence, the target architecture, the features to build.
- `new-ash-project` designs a new product with you through an interview and writes the
  same analysis.
- `ash-bootstrap` creates the project from a verified starter, fills its instructions
  from the analysis, verifies it to a running release, and writes a handoff.
- `next-slice`, installed into the project, implements one user-visible slice at a time:
  Ash resources to Vue screens, verified by the gate and by screenshots, committed. A
  request outside the analysis becomes a feature in its registry first.

## The stack

Elixir, Phoenix, Ash with AshPostgres, LiveView hosting LiveVue: every screen is a Vue
component, shadcn-vue on Tailwind. Optional Ash extensions are selected only when the
analysis names a behavior that needs them. The image is built and proved in CI and runs
on Swarm (the default), Kubernetes, or natively. Full policy:
[`STACK_POLICY.md`](skills/ash-bootstrap/references/STACK_POLICY.md).

## Install

[Quick start](#quick-start) covers every agent. In Claude Code the plugin system works too
(skills then carry the `ash-skills:` prefix; do not combine it with `install.sh`'s links,
which it then skips):

```text
/plugin marketplace add Egorrko/ash-skills
/plugin install ash-skills@ash-skills
```

The interview uses a `grilling` skill, and edits of the project's `CLAUDE.md` a
`writing-for-agents` skill, when the agent has them
(`npx skills add mattpocock/skills`, or `/plugin install mattpocock-skills@claude-plugins-official`).

Toolchain: git, PostgreSQL (a container is fine:
`docker run -d --name pg -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust postgres`), Docker
for the image check. Elixir, Erlang and Node can be missing when [mise](https://mise.jdx.dev)
is installed (`curl https://mise.run | sh`): `new-app` installs the starter's versions, Erlang
precompiled, in about 7 seconds.

A new project takes about 10 seconds after the first one: compiled dependencies are cached
in `~/.cache/ash-bootstrap` (the first project of a starter version compiles them, about
four minutes).

## Run

Both analysis skills write the directory `product/` one level above where they run, and
the target goes beside it, so give them a workspace directory:

```bash
mkdir ~/work/myapp && cd ~/work/myapp
git clone <source-url> source && cd source    # start your agent here
```

```text
/replatform-to-ash myapp
/ash-bootstrap
```

For a new product, start the agent in the empty workspace and run
`/new-ash-project myapp`.

The bootstrap stops after the handoff. Start a new session in the target, so its
`CLAUDE.md` and skills load, and run `/next-slice` once per slice:

```bash
cd ~/work/myapp/myapp    # start your agent here
```

Every skill keeps its progress in `product/README.md`, so an interrupted session resumes
where it stopped.

## The analysis

The analysis is a directory, not one file: parallel copies of the target edit it at
once, and an agent reads only the part it needs. Before the bootstrap it is
`<workspace>/product/`; `/ash-bootstrap` copies it into the target as `docs/product/`.

- `README.md`: metadata, progress, feasibility, purpose and glossary, actors, deviations
  in brief, the areas with their status. The entry point, about 250 lines.
- `scenarios.md`, `domain.md` (model and rules), `access.md`, `background.md`,
  `integrations.md`, `ui.md`, `migration.md` (replatform only), `architecture.md`
  (dependencies, target architecture with deviations and runtime, bootstrap command).
- `questions.md`: open questions, one `### Q-<slug>` heading each, with what it blocks,
  its kind and status.
- `features/<area>.yml`: the work registry, one file per area; each feature has an id,
  its scenario, a status (planned, in-progress, done), acceptance and short notes.
- `decisions/NNNN-<slug>.md`: the owner's and the agent's decisions, proposed or accepted.
- `history/`: archive of finished material, not read by default.

The template is `skills/ash-bootstrap/templates/product/`.

## Layout

- `skills/ash-bootstrap/starter/`: the verified project `bin/new-app` copies and renames
  (0.2.5: SSR, daisyUI and Swoosh out, per-copy databases, `mise.toml`; see `STARTER.md`).
- `skills/ash-bootstrap/references/`: the stack policy, the Ash feature catalog with the
  installer grammar, known installer defects with the versions they were seen on, and a
  runtime outside containers.
- `skills/ash-bootstrap/templates/`: the pipeline's contracts (the `product/` analysis directory, the handoff,
  the `next-slice` skill), the target's `CLAUDE.md`, hook and screenshot script, lint and
  Credo configs, deploy files with the CI image workflow.

The installer defects list is kept current by the bootstrap itself: at the end of a run it
proposes the entries that reproduced, stopped reproducing, or are new.

## License

MIT
