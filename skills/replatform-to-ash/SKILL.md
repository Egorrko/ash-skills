---
name: replatform-to-ash
description: Analyze the web application in the current repository and write the product/ analysis directory that /ash-bootstrap builds the Ash target from.
argument-hint: "[target-app-name]"
disable-model-invocation: true
---

# Analyze a web application for replatforming to Ash

`<skill-dir>` below is the directory holding this file (Claude Code also exposes it as `${CLAUDE_SKILL_DIR}`); `<skills-root>` is its parent, where the sibling skills live.

Run from the source repository root. The output is the directory `../product/` in the workspace directory beside the checkout, so the source repository stays clean. It is a copy of `<skills-root>/ash-bootstrap/templates/product/`: `README.md` is the entry point and the progress record, each topic is its own file (`scenarios.md`, `domain.md`, `access.md`, `background.md`, `integrations.md`, `ui.md`, `migration.md`, `architecture.md`, `questions.md`), the work is `features/<area>.yml`, decisions are records in `decisions/`. Each file's template text says what goes in it.

The target application name is `$ARGUMENTS`, else the repository name with an `_ash` suffix, normalized to an OTP application name: lowercase snake_case starting with a letter, so `some-repo` becomes `some_repo_ash`. The target path is the sibling `../<name>`.

If `../product/` exists with unticked analysis items in its `README.md`, continue from the first of them. One whose bootstrap items are ticked belongs to a finished run: the target it describes is now the source being replatformed. Ask the user before moving it aside to `../product.<date>/`, then start fresh; the old analysis, the source's own `docs/` (with its `docs/product/`, when it has one) are evidence about the product, including the decisions that were reversed and why. The new target name differs from the source's application name.

## Write as you read

Copy the template directory to `../product/` first and fill the metadata in `product/README.md`: origin, revision, target name, target path. Then fill one file at a time as each area is understood, append ` — done` to its top heading, and tick the progress items in `product/README.md` as their files complete. The directory on disk is the analysis; the context window only ever holds the file in progress. Fact-finding that outgrows a file (a vendor protocol, a wire format) goes to `../notes/` beside it.

Order: Feasibility, purpose, glossary and actors in `README.md`; then `scenarios.md`, `domain.md`, `access.md`, `background.md`, `integrations.md`, `ui.md`, `migration.md`; then `architecture.md`; then `features/`; `questions.md` and `decisions/` grow throughout. `architecture.md` sections Target dependencies and Bootstrap command belong to the bootstrap.

## Feasibility first

A replatform pays off only when the target can be shown to behave like the source and someone will keep it. Before the full reading, answer Feasibility in `product/README.md` from a survey: the file tree, dependencies, routes, the database, deployment files, the README, the commit history, and the user's answers about people.

Done: every question answered with its evidence. All answers good: write `Decision: go` and continue. Any answer bad (no oracle the agent can run, a library to rewrite, upstream releases the product lives on, nobody to maintain the target) goes to the user with its evidence and a proposal: a pilot feature, one scenario built end to end, that measures the bad answer (time per feature, defects found against the oracle, the size of the rewrite). The full analysis waits for the user's decision, and Feasibility records it (and a record in `decisions/`).

## Read the source as evidence

Read `AGENTS.md`, `CLAUDE.md`, documentation, and conventions as evidence about the product, then the code behind each analysis file: dependencies and runtime configuration; models, migrations, seeds, and constraints; routes, navigation, APIs, serializers, and schemas; business services and tests; authentication, roles, ownership, and tenancy; scheduled and background work; integrations; frontend components, state, realtime, drafts, and offline behavior; deployment files. Call sites and tests decide which behavior belongs in the target product.

A source without a backend of its own (a single-page app on Supabase, Firebase, a third-party API, or browser storage) keeps its product in what the client reads and writes: the hosted schema and its migrations, row-level security policies (these are `access.md` rules), generated types, every API call with its payload, stores and their persistence. Data living in the vendor is `migration.md` work: export, identifiers, files, and the cut-over.

The source's database server decides `migration.md`: PostgreSQL carries over; another server makes it a data migration and triggers the database question in `STACK_POLICY.md`, "Database".

Every claim in the analysis carries a `file:line` reference, and every constant, sentinel, digest, format, and default appears as its exact literal.

Size the reading first: count the source files and see which areas exist.

- A source of roughly a hundred files or fewer: read it yourself. One reader who has seen everything writes a better analysis than several who each saw a slice.
- A larger source: delegate one subagent per area that carries material (data model, routes and API, background work, frontend, deployment, tests), skipping empty areas. Write the files yourself from their notes.

A subagent's return is evidence, not summary: `file:line` with the code for every assertion; the exact literal for every constant; and anything that looks wrong in the source, reported as a finding: missing transactions and locks, absent unique constraints, sentinels standing in for state, swallowed errors, defaults that contradict surrounding code. Prose comes back for the code behind it. The defects worth finding live in details a summary drops.

## Capture the screens

The owner judges the target by how it looks and behaves, so the source's screens are part of the evidence. Run the source with its own development command, walk every route its router defines, and screenshot each screen with Playwright, installed in `../notes/.shot/` rather than the source: desktop size and 390×844, in each state that changes the screen (empty, filled, error, signed out, each role). Name them `<route>--<state>[--mobile].png` in `../notes/screens/`; `ui.md` lists them. A screen behind a login uses a test account the user provides; ask once, for all of them. Done: every route has its screenshots, or a `Q-` entry in `questions.md` saying why it has none and what would get it.

## Design the target

`architecture.md`, Target architecture proposes the Ash Domains, Resources, actions, policies, jobs, LiveViews, and LiveVue components, following `<skills-root>/ash-bootstrap/references/STACK_POLICY.md`. Domain boundaries follow business behavior, not the source layout. The contract to preserve is what users see and do, plus every API a client outside the repository calls (`integrations.md` names the client); the source's own frontend-to-backend endpoints are evidence about behavior, and LiveView replaces them. Admin screens become features on the admin shell in the policy. The runtime profile follows where the organisation runs services (the source's deployment files, or the user), and the registry and cluster conventions come from the same place, or stay open questions. Any departure from the policy goes into `architecture.md`, Deviations with its evidence, with one line in `README.md`, Deviations; a constraint the source only asserts (a comment, a doc, a past decision) is checked before it becomes a deviation, or goes to `questions.md` with the check that would settle it.

A source carries its age in behavior too: features built for limits that no longer hold, workarounds that became features, two generations of one thing side by side (two chart engines, two permission models). Each scenario in `scenarios.md` and each rule in `domain.md` gets a **verdict**:

- **carry**: users rely on it as it is;
- **redesign**: the need stays, the source's way of meeting it goes; the analysis states the new behavior;
- **drop**: nobody needs it.

The evidence is usage: production data on what is used and how often, the owner's word, the commit history. A behavior without evidence is carry, with a `questions.md` entry naming the evidence that would change it. Redesign and drop are the owner's decisions: put them to the owner as one list per area, each with its evidence, and record the answers in `decisions/`.

The source's components follow its framework. Vue or Nuxt components carry over: markup and styles stay, data arrives as props from the LiveView instead of from fetches and stores. React, Svelte, or anything else is rewritten in Vue, and the reference screenshots are its specification. `architecture.md` says which, per area.

`features/` holds one `<area>.yml` per area (format in `features/README.md`): every carried or redesigned scenario becomes features in build order, each pointing at its scenario, and the Areas table in `README.md` lists every area file. The first feature carries its full `plan`, user-visible start to finish; a pilot the user chose at Feasibility is the first. `questions.md` holds what stays ambiguous, one `### Q-<slug>` each, stating which feature it blocks.

## Done

`product/README.md` is ready when every file is written with references and marked done, every area has its features file and its row in Areas, the first feature has its `plan`, and analysis items A0–A4 are ticked. Then tell the user to run `/ash-bootstrap`, here or in a fresh session.
