# ash-skills

Claude Code skills that take a product, from an idea or from an existing app, to a
Phoenix + Ash + LiveVue repository built for an owner who reads tests and behavior
rather than code, then implement it slice by slice.

```
/replatform-to-ash  (from a source repo root)  ─┐
                                                 ├─→ product/ ─→ /ash-bootstrap ─→ target repo ─→ /next-slice, per slice
/new-ash-project    (from an empty workspace)  ─┘
```

- `/replatform-to-ash` reads an existing app, backend or frontend-only (Supabase, Firebase,
  a third-party API). It first checks the move is feasible (volume, an equivalence oracle,
  libraries with no Elixir counterpart, upstream, maintainers) and proposes a pilot slice
  when it is doubtful. Then it screenshots every screen and writes the analysis: domain
  model, rules with `file:line` evidence, the target architecture, the features to build.
- `/new-ash-project` designs a new product with you through an interview and writes the
  same analysis.
- `/ash-bootstrap` creates the target with the latest generators, installs the stack and
  its quality harness, verifies it to a running release, and writes a handoff.
- `/next-slice`, installed into the target, implements one user-visible slice at a time:
  Ash resources to Vue screens, verified by the gate and by screenshots, committed. A
  request outside the analysis becomes a feature in its registry first.

## Quick start

Paste this to your coding agent (Claude Code, Codex, OpenCode, Gemini CLI, Cursor, any
agent that reads `SKILL.md` skills), on Linux:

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
(about four minutes; after that a new project takes about ten seconds).

Then start a new agent session in an empty workspace and ask for `new-ash-project`
(Claude Code: `/new-ash-project myapp`):

```bash
mkdir -p ~/work/myapp && cd ~/work/myapp
```

The interview ends with the analysis in `product/`; `ash-bootstrap` builds and verifies the
project from it; a new session in the project runs `next-slice`. Moving an existing app
instead: see [Run](#run). macOS is not supported yet.

## The stack

Elixir, Phoenix, Ash with AshPostgres, LiveView hosting LiveVue: every screen is a Vue
component, shadcn-vue on Tailwind. Optional Ash extensions are selected only when the
analysis names a behavior that needs them. The image is built and proved in CI and runs
on Swarm (the default), the organisation's Kubernetes, or natively. Full policy: [`STACK_POLICY.md`](skills/ash-bootstrap/references/STACK_POLICY.md).

The quality harness is what lets you not read the code: every class of agent mistake
turns one gate, `mix precommit`, red.

- **Contract**: [`live_vue_contract`](https://github.com/Egorrko/live_vue_contract)
  checks `<.vue>` tags against `defineProps<T>()` and `pushEvent`/`handle_event`
  against `useLiveEvents<T>()`, at compile time and in tests, with a coverage report.
- **Typed client**: strict TypeScript, `vue-tsc` and vitest in the gate.
- **Client lint**: oxlint (plain and type-aware), ESLint for Vue templates and
  accessibility, Stylelint, knip, dependency-cruiser.
- **Architecture checks**: Credo with project checks (`Repo` and `authorize?: false`
  only in listed files, every domain declares its boundary with an explicit export list,
  600 lines per file) and `boundary` between Ash domains.
- **Security**: sobelow, `mix hex.audit` and `mix deps.audit` in the gate.
- **Eyes**: Playwright and `bin/shot.mjs` screenshot any page as any user through a
  dev-only login route; a replatform compares each screen with the source's.
- **Instructions**: a hand-written `CLAUDE.md` with the product glossary, and a hook that
  names the skill to load when an edit touches an Ash resource or a Vue file.

## Install

[Quick start](#quick-start) covers every agent. In Claude Code the plugin system works too
(skills then carry the `ash-skills:` prefix; do not combine it with `install.sh`'s links,
which it then skips):

```text
/plugin marketplace add Egorrko/ash-skills
/plugin install ash-skills@ash-skills
```

The interview uses a `grilling` skill when the agent has one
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
