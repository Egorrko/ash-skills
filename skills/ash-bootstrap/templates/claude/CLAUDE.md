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

- While working run your own tests: `mix test <files>`, `npx vitest run <file>`.
- `bin/gate` checks a change: it takes the steps from the diff, says why and prints every failure at once (`--dry` only says). A wrong choice is mended in its table, for everybody.
- `mix precommit` is every check, once per merge: take the main branch into the branch, run it there, fix everything red. The main branch takes the result by fast-forward: it is the same code, so it is not checked again.
- A red check says how to mend the code. An exception in `.credo.exs` is for code that is right as it is, and carries its reason; code squeezed to fit a limit is not mended.

## How it is built

The checks hold most of this; know it before you write.

- **A screen** is `use AshLiveVue`: `data` for what it shows, `act` for what a person does, an Ash action behind each; Vue calls them with `useScreen`. A `handle_event` is only for what is not a record, and its `pushEvent` goes through `useLiveEvents`.
- **The design kit** draws the screen: the parts of `assets/components/ui` on the tokens, all on `/dev/ui`. Read `docs/ui.md` before a new screen, a new part or a change of the look. One main action per screen; a name is shown in full, with at most two actions beside it and the rest under "More"; a list has an empty state.
- **LiveView and Vue** share a contract (`live_vue_contract`): fix the side that is wrong. `assets/vue/contract*.json` and `assets/lib/screens/` are generated and committed.
- **Ash.** Product code reaches the database through Ash actions, with the actor, so the policies decide. A domain lists by name whom it calls and what it exports (`use Boundary`); a cycle means the behavior belongs elsewhere. "At most one" (one active loan of a tool) is an identity with `where` and its `identity_wheres_to_sql`, not a `validate`: two requests at once both pass a validation, and `AshLiveVue.AtOnce` finds it. Migrations are generated, `mix ash.codegen <name>`; by hand only for data.
- **Client logic** that is more than markup is a `.ts` module with a vitest test.
- **The outside.** HTTP goes through Req with options from config (`config :<app>, :<name>_req_options`, in `config/test.exs` `plug: {Req.Test, <Module>}`). Shell, OS and bots sit behind a behaviour chosen in config, with an in-memory fake in tests.
- **A test** waits for another process with `eventually/2` (`test/support`), never `Process.sleep`.
- **A comment** says why the code is so, in words that stay true when the plan is archived.
- **`dev/`** holds what must not reach the release: dev routes, demo data, dev-only mix tasks.
- **Libraries:** `mix usage_rules.docs Module.fun`, `mix usage_rules.search_docs "query" -p package`. Their skills in `.claude/skills` are built by `mix precommit`: a hand edit is lost.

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

- A new screen starts as its Vue component and its `<Screen>.sample.ts` in its own branch, the owner judges it on `/dev/ui`, then it gets real data.
- The owner's mockups (Figma frames, sketches) go to `docs/notes/design/<date>-<screen>`: a guide to content and states; a difference is a defect only where the result is worse.
- A visual change: `bin/walk [/path]` with the server running names what only a browser sees, by size and theme; then read a screenshot, `node bin/shot.mjs <path> out.png`, phone `--size 390x844`. Both sign in `--as <name>`.
- A fresh worktree becomes a working copy with `bin/copy`: dependencies, build, ports and databases of its own. Start its server on the ports of its `.env`: `set -a; . ./.env; set +a; mix phx.server`.
- The running app answers what the code does not: `bin/app eval '<Elixir>'`, `bin/app sql`, `bin/app logs`. Look there before guessing why a screen or an action misbehaves. Call the `bin/app` of your own copy; it takes the place of Tidewave's MCP server, which a session shares among all its subagents, whatever copy they are in.

## Docs

- `docs/product/`: what the product must do; `README.md` there says which file holds what, open only those the work touches. An owner's decision or a new principle goes into the file it concerns, with its date; a number, a limit or a field lives only in the code.
- `docs/product/features/<area>.yml`: a change that adds or changes a feature edits its entry in the same commit.
- `docs/product/questions.md`: open questions, agent decisions to confirm, owner actions.
- `docs/product/decisions/NNNN-<slug>.md`: a decision that changes how the code is built, with the options and why; `status: proposed` until the owner accepts it. A later one supersedes it, the old one says so.
- `docs/notes/`: facts found while building (an external API, a measurement, a spike).
- `docs/product/history/` and `docs/BOOTSTRAP_HANDOFF.md`: the past, open them only when asked about it.
- Progress is what `features/` and git say; reports of progress are not written. Open GitHub issues hold only the work in progress and its blockers.
- This file is read on every turn. A new rule goes to a check, a hook or a setting first; here only what they cannot hold, in one line, and what it replaces goes. Load the `writing-for-agents` skill before editing it, when it is installed.
<Source product, for a replatform: `<SOURCE_PATH>` is the authority on existing behavior,
 `docs/notes/screens/` holds its screenshots: a guide to content and states, not a pixel
 target.>
