# <Product>

The product analysis: what the product must do and why. This file is the entry
point and stays short (~250 lines); each topic lives in its own file below, so
parallel work in separate copies rarely touches the same file. Before the
bootstrap the directory is `product/` in the workspace; in the target it is
`docs/product/`.

## Metadata

- Origin: source repository `<path>` at revision `<sha>` | new product
- Target application: `<otp_app_name>`
- Target path: `<absolute path>`
- Analysis date:
- Toolchain versions, the PostgreSQL server used, unavailable tools (bootstrap fills this):

Fact-finding that outgrows a file (protocol dumps, reverse-engineering notes,
vendor API traces) lives in `notes/` beside this directory and is referenced
from the file that needs it. The bootstrap copies `notes/` into the target's
`docs/notes/`.

## Progress

Tick each item when it finishes. A resumed run continues from the first unticked
item after confirming the recorded state against the filesystem. A finished
file gets ` — done` appended to its top heading.

Analysis (`/replatform-to-ash` or `/new-ash-project`):

- [ ] A0. Feasibility answered, and the user's decision recorded when an answer was bad
- [ ] A1. Purpose, glossary and actors below; `scenarios.md`, `domain.md`, `access.md`, `background.md`, `integrations.md`, `ui.md` written, and `migration.md` for a replatform
- [ ] A2. `architecture.md` target architecture written, runtime profile decided, deviations recorded with evidence
- [ ] A3. `features/` has a file per area with its features, the first one agreed and planned in full; the Areas table below filled
- [ ] A4. `questions.md` holds every open question

Bootstrap (`/ash-bootstrap`):

- [ ] B0. Toolchain checked
- [ ] B1. Dependencies selected (`architecture.md`, Target dependencies) and target created at the path above with the command in `architecture.md`, Bootstrap command
- [ ] B2. UsageRules skills, `CLAUDE.md`, skill hook, component layer, `next-slice` installed
- [ ] B3. Quality harness installed, each part's check passed
- [ ] B4. Bootstrap verified, deployment artefact in place, target committed at revision: <sha>
- [ ] B5. `product/`, notes and handoff copied into the target as `docs/product/`, `docs/notes/`, `docs/BOOTSTRAP_HANDOFF.md` and committed

## Feasibility

Answered before the full analysis, each with its evidence. A new product writes
`Not applicable: new product.` and names only the owner and the maintainers.

- **Volume**: files and lines per area, screens, integrations, a first count of features.
- **Oracle**: what shows the target behaves like the source: the owner's
  specification, the source's tests, production data compared side by side; and
  whether the agent can run it.
- **Libraries**: each capability the source takes from a library with no Elixir
  counterpart (a SQL parser, a rendering engine, a vendor SDK), with what a
  rewrite of it would take.
- **Upstream**: what the source receives from a project it follows (a fork, a
  vendor release), how often, and what stops arriving after the move.
- **People**: the owner who decides product questions, and who maintains the
  target afterwards.
- **Decision**: go, a pilot feature first (which scenario, what it measures), or stop.

## Purpose

The product, its users, and the value it provides.

### Glossary

The words the owner and the users call things by, each with what it is and where
it lives in the target (module, route, component). Synonyms point at one term.
The bootstrap carries this list into the target's `CLAUDE.md`: an agent that
hears a term finds its code without guessing.

The owner's decisions (dated: the decision, what it replaced, and why) are
records in `decisions/`; code and the other files point at them by number.

## Actors and roles

Identity, roles, ownership, and allowed operations. The rules that enforce them
are in `access.md`.

## Deviations

One line per place this product leaves `STACK_POLICY.md`: the policy element
and its replacement. The reason and evidence are in `architecture.md`,
Deviations. `None.` is the usual entry.

## Areas

In build order: the next feature is the first `planned` one in the first area
that has one.

| Area | Status | Features | Scenarios |
| --- | --- | --- | --- |
| <area> | planned / in progress / done | [`features/<area>.yml`](features/<area>.yml) | `scenarios.md`, <heading> |

## Files

| File | Holds |
| --- | --- |
| `README.md` | metadata, progress, feasibility, purpose and glossary, actors, deviations in brief, areas |
| `scenarios.md` | end-to-end user scenarios |
| `domain.md` | domain model and business rules |
| `access.md` | authentication and authorization |
| `background.md` | background and scheduled work |
| `integrations.md` | external integrations |
| `ui.md` | screens and frontend behavior, client devices |
| `migration.md` | data migration and compatibility (replatform only) |
| `architecture.md` | target dependencies, target architecture with deviations and runtime, bootstrap command |
| `questions.md` | open questions, one heading each |
| `features/` | the work registry, one file per area; format in `features/README.md` |
| `decisions/` | the owner's and the agent's decisions, one record each; format in `decisions/README.md` |
| `history/` | archive of finished material, not read by default |
