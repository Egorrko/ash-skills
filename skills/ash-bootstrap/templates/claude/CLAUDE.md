<!-- Template: bin/new-app puts it at the project root as CLAUDE.md (AGENTS.md links to it);
     /ash-bootstrap fills the <...> fields from docs/product/. Keep it short: every line is
     read on every turn. Detail goes to docs/ behind a pointer. -->
<Product> — <one line from docs/product/README.md, Purpose>. Phoenix + Ash + LiveVue: every screen is a Vue
component in `assets/vue` hosted by a LiveView.

## Glossary

<From docs/product/README.md, Glossary: each term the owner uses, what it is in the product, and the
module, route, or component it lives in. Synonyms point at one term. A term the owner
stopped using is listed with the one that replaced it. One line per term: the owner's word,
what it is in a phrase, the module or route. How it behaves goes to the module's @moduledoc
or docs/product/, not here.>

## Done means green

`bin/gate` is the check of a change: it looks at the diff, runs what it can break side by side, says why, and
prints every failure at once; `--dry` only says, `--with <step>` adds one. Nobody leaves a step out by hand: a
wrong choice is mended in its table. While working, run less: `mix test <files>`, `npx vitest run <file>`.
`mix precommit` is the gate with every check (`bin/gate --all`), once per merge: take the main branch into the
branch, run it there, fix everything red; the main branch takes the result by fast-forward: it is the same code,
so it is not checked again.

- A screen is `use AshLiveVue`: `data` for what it shows, `act` for what a person does, an Ash
  action behind each; Vue calls them with `useScreen`. A `handle_event` is only for what is not
  a record, and its `pushEvent` goes through `useLiveEvents`. `mix compile` names a wrong
  declaration with its line and the fix. `assets/lib/screens/` is generated and committed.
- `live_vue_contract` checks props (`defineProps<T>()`), events and the answers of acts between
  LiveView and Vue: a compile error or a failing test names the component and the key. Fix the
  side that is wrong; `assets/vue/contract*.json` is generated and committed.
- Product code reaches the database through Ash actions; `Repo` is called only in the
  files `.credo.exs` lists with a reason. An Ash call goes with the actor, so the policies
  decide; `authorize?: false` appears only in the files `.credo.exs` lists with a reason.
- Each Ash domain declares `use Boundary` with the domains it calls and `exports` an
  explicit list: its facade and what others use, never `:all`. A new dependency goes
  into that list on purpose; a cycle means the behavior belongs elsewhere.
- Client logic that is more than markup goes into a `.ts` module with a vitest test.
- A file holds at most 600 lines (`Checks.FileLength`; precommit names the ones past 570).
  A longer one is split by responsibility or listed in the check's `excluded` in
  `.credo.exs` with the reason; squeezing code to fit the limit is not a fix.
- External HTTP goes through Req with options from config (`config :<app>, :<name>_req_options`);
  `config/test.exs` sets `plug: {Req.Test, <Module>}`. Other side effects (shell, OS,
  bots) sit behind a behaviour chosen in config; tests use an in-memory fake.
- A test waits for another process with `eventually/2` (`test/support`), never
  `Process.sleep`.
- A comment says why the code is so, in words that stay true: no slice numbers, review or
  audit ids, or sections of a document that will be archived.
- Code that must not reach the release (dev routes, demo data, dev-only mix tasks) lives
  in `dev/`.

## Autonomous work

Without the owner in the loop an agent fixes bugs, writes tests, refactors inside a module,
and builds a feature whose decisions are already in `docs/product/`. It does not decide for
the owner: who sees and changes what (policies, roles, accounts), the data model (a new Ash
resource, a migration of existing data), a new domain dependency in `use Boundary`, a new
library or external service, loosening a gate (`.credo.exs`, `credo/`, the lint configs).
Such a question goes to `docs/product/questions.md` as `kind: blocking` with the options, and
the work moves on to what it does not block. A cheap default the agent took itself is a
`kind: decision-to-confirm` entry there, with the alternative.
Each piece of work lives in its own copy and branch; a green branch is merged without waiting.
`bin/arch-touch <branch>` lists what in its diff is an owner's decision: the merge report
names each hit, and the owner may revert it later.

## Look at the screen

Screen design happens in the stack: a new screen starts as its Vue component on sample data in
its own branch, the owner judges it live, then it gets real data. No standalone HTML mockups.
The owner's mockups (Figma frames, sketches) go to `docs/notes/design/<date>-<screen>` and are
that screen's reference; a reference is a guide to content and states, and a difference is a
defect only where the result is worse.

A visual change is checked by its screenshot: `node bin/shot.mjs <path> out.png`, signed
in: `--as <name>` (dev route `/dev/login/:name`), phone: `--size 390x844`. Read the image
and the console errors the script prints. Clicks are a separate script beside it.
A fresh worktree becomes a working copy with `bin/copy`: dependencies, build, ports and databases of its own,
in seconds. It runs its own server on the ports of its `.env` (`set -a; . ./.env; set +a; mix phx.server`) and
shoots with `--base http://localhost:<PORT>`.

The running app answers questions the code does not: `bin/app eval '<Elixir>'`, `bin/app sql`,
`bin/app logs`, `bin/app docs Module.fun/arity`. Look there before guessing why a screen or an
action misbehaves. It finds the dev server started from its own checkout, so in a copy call the
copy's `bin/app`; the first line of the answer names the directory. Do not add Tidewave as an MCP
server: a session has one for all its subagents, and they would look into the wrong copy.

## Ash

A change of an Ash resource, a LiveView or the LiveVue bridge starts with its skill: `ash-framework`, `phoenix-framework`, `live-vue` (`.claude/skills`, built by `mix precommit` from the installed libraries, never edited by hand).

Migrations are generated: `mix ash.codegen <name>` after a resource change, never written
by hand except for data migrations. Docs: `mix usage_rules.docs Module.fun`,
`mix usage_rules.search_docs "query" -p package`.

## Docs

- `docs/product/`: what the product must do. `README.md` is the entry: purpose, glossary,
  roles, the areas and which file holds what; open only the files the work touches. An
  owner's decision or a new principle goes into the file it concerns, with its date; a
  number, a limit or a field lives only in the code.
- `docs/product/features/<area>.yml`: the work, one entry per feature with its status;
  a change that adds or changes a feature edits its entry in the same commit.
- `docs/product/questions.md`: open questions, agent decisions to confirm, owner actions.
- `docs/product/decisions/NNNN-<slug>.md`: a decision that changes how the code is built (an
  engine, a model, a contract), with the options and why; `status: proposed` until the
  owner accepts it; a later one supersedes it, the old one says so.
- `docs/product/history/`: finished material; not read by default.
- `docs/BOOTSTRAP_HANDOFF.md`: how the project was created; it does not change.
- `docs/notes/`: facts found while building (an external API, a measurement, a spike);
  `docs/notes/design/`: the owner's mockups.
- Progress is what `features/` and git say; no separate progress reports, no HTML reports.
  Open GitHub issues hold only the work in progress and its blockers.
<Source product, for a replatform: `<SOURCE_PATH>` is the authority on existing behavior,
 `docs/notes/screens/` holds its screenshots: a guide to content and states, not a pixel
 target.>
