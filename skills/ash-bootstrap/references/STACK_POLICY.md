# The Phoenix + Ash + LiveVue stack

The target stack shared by every project the bootstrap creates.

## Foundation

Elixir and OTP, Phoenix, Ash, PostgreSQL through AshPostgres, Phoenix LiveView,
LiveVue, UsageRules.

What phx.new adds and a product rarely uses stays out until a behavior in the
analysis needs it: mail (Swoosh, the `Mailer` module, `/dev/mailbox`) is the
`swoosh` feature in `ASH_FEATURES.md`, and daisyUI is not part of the stack.

## Database

PostgreSQL. AshPostgres is the data layer Ash's extensions are built against, and
the Ash data layers published on Hex are PostgreSQL and SQLite. A source on
another server (MySQL, SQL Server) moves its data to PostgreSQL in `product/migration.md`.
Where the organisation runs that other server and has no PostgreSQL yet, getting
one is a question for whoever runs its databases: `product/architecture.md`
records the server the target needs, `product/questions.md` the question, and
the features that touch data wait for it.

## Web architecture

The entire application UI is built with LiveVue components hosted by LiveView.

- LiveView owns routing, sessions, authoritative server state, subscriptions, and server-driven updates.
- Vue is the component and rendering layer for every screen: forms, CRUD, navigation, filters, dashboards, complex interactions.
- Persisted product state flows through Ash actions.
- Local component state stays in Vue and synchronizes with LiveView through explicit props and events.

A product whose client cannot run this layer (a device whose browser is too old
for the component layer's CSS, for example) replaces it in `product/architecture.md`,
Deviations, with the evidence that the client cannot run it. This is a rare
exception: the default holds for every product that does not prove otherwise.

## Component layer

shadcn-vue with Tailwind. It is a CLI that copies component source into the
project rather than a dependency, built on Reka UI, which arrives as its runtime
dependency.

Installed by the bootstrap: `reka-ui`, `class-variance-authority`, `clsx`,
`tailwind-merge`, `tw-animate-css`, `@lucide/vue` for icons, `@vueuse/core` for
composables. Added by the first screen that needs them: `motion-v` for
animation, `echarts` with `vue-echarts` for charts.

- Add components one at a time through the shadcn-vue CLI. The copied source is
  project code, edited in place rather than wrapped. It receives no upstream
  updates; fixes are ported by hand.
- `components/ui` holds the generated primitives; a `vue` directory holds pages
  and product components.
- One design kit, described in `docs/ui.md` of the target. The names stay those of
  Tailwind and shadcn, which a model knows; the values are tokens, a file per
  look. What a screen kept mending by hand (the height under a finger, the colour
  of an error) is inside the part, and the lint refuses it on the screen. Every
  product has a look of its own, made from an idea of that product; it changes the
  values, the shape of the parts included, and never the markup.
- shadcn-vue is a base, not a ceiling. Reach for Reka UI directly when a behavior
  has no generated primitive, and write product components freely.
- One component library. Phoenix-side component packages target LiveView
  templates and overlap with this layer.
- Portal-based components (dialog, sheet, popover, tooltip) render outside the
  component root. This works with LiveView, and it is the first place to look
  when the DOM and LiveView disagree.
- No daisyUI and no Phoenix theme: `core_components.ex` keeps flash, icon and
  error translation on the same tokens (`bg-card`, `text-destructive`). Two
  styling systems in one product drift apart on the first screen.
- Tailwind scans only the paths `app.css` names with `@source`
  (`source(none)`): `../vue`, `../components`, `../lib` and the web layer. A
  package that renders its own markup adds its directory, or its pages ship
  unstyled. The sign-in of `bin/add-login` is made of the project's own parts and
  needs no line.
- SSR is off: `config :live_vue, ssr: false`, one Vite build, no `js/server.js`.
  The dead render is a skeleton with the Vue mount point, and data arrives after
  the connected mount (`start_async`), so a read is not paid for twice. In-VM
  SSR (`LiveVue.SSR.QuickBEAM`) runs QuickJS, which has no `Intl`: on one
  project 8 of 17 screens answered 500 on `Intl.DateTimeFormat`. A product that
  needs SSR (a public page for search engines) turns it on in `product/architecture.md`, Deviations,
  with a dead-render test that requests every screen without a socket and
  expects 200 and its rendered markup.

- `live_vue` comes from the fork `Egorrko/live_vue`, not from Hex: in 1.2.3 an
  update that arrived while a form or a call waited for its answer was lost or
  applied twice, a prop computed in the template was compared with the wrong
  value, and a closed component stayed alive until the next page. The line in
  `mix.exs` needs `override: true`, since other packages ask for the one of Hex.
  Back to Hex when a release has these fixes.

## Screens

A screen is a LiveView with `use AshLiveVue` (`ash_live_vue`): `data` names what it
shows and which resources make it stale, `act` names the Ash action behind each
thing a person does. The library checks the input, finds the record under the
person's own rights, calls the action, turns a refusal into words and tells the
other open screens; `mix compile` writes the typed client the Vue component calls
with `useScreen`. A right or a rule then lives in one place, the action, and an
agent has no event handler to forget the check in.

- An ordinary `handle_event` stays for what is not a record: a control of a
  running process, a cursor. It goes through `useLiveEvents`.
- `once: true` is the default for a create, an update and a destroy of a stored
  record; not for an action that itself calls another service.
- The library is early and has one author: names may change, so the dependency is
  an exact commit. A product already on `handle_event` moves one screen at a time;
  both work in one application.

## Forms

A form of an act: a `ref` per field, `act.x.problems(input)` before sending,
`field` of the refusal after, shown in the `FieldError` of its `Field` (`docs/ui.md`). A form with nested objects or field arrays takes
`AshPhoenix.Form` on the server with `useLiveForm` from LiveVue on the client.

Fields are written out explicitly. shadcn-vue's AutoForm exists only in the
pre-Tailwind-4 line and targets zod v3; generating field schemas from Ash was
evaluated and rejected (`ASH_FEATURES.md`, `ash_typescript`). Revisit only with a
project whose screens are mostly forms, and measure on the third one before
building anything.

## Application architecture

- Cohesive Ash Domains model business capabilities; boundaries follow business
  behavior, not the source repository layout.
- Product behavior lives in Resources, actions, policies, calculations,
  validations, and changes.
- Deterministic business rules stay in deterministic Elixir code.
- AshOban carries durable or scheduled work.
- An API that a client outside the repository calls (a mobile app, another
  service, a webhook sender) is a contract and is preserved. The source's own
  frontend-to-backend API is not: LiveView replaces it, and what the user sees
  and does is the contract.
- Domain boundaries are declared in code and checked (Quality harness,
  "Architecture checks").
- Every optional dependency is justified by a concrete behavior in the analysis;
  `ASH_FEATURES.md` is the catalog and the selection rules.

## Admin screens

Admin screens are product screens, built as slices on one shell. `ash_admin`
generates a raw table per resource: an operator's view behind the superadmin
check at most, since it carries no workflow, no per-section rights and no record
of who changed what. The shell:

- **Permissions catalogue**: one module lists the admin sections in display
  order, each with its label. A user holds a section at `read` or `write`.
- **Access roles**: a role grants sections at levels, users hold roles (or the
  product's existing groups map onto them), and a superadmin list in a runtime
  variable holds every section.
- **Policy check**: `authorize_if {Can, permission: :section, level: :read}` in
  each admin resource's policies. It reads the actor's levels on every check, so
  revoked access stops writes from a tab that is still open.
- **Section bar**: one Vue component lists the screens the user may open, built
  from the catalogue, on every admin page.
- **Journal**: each admin write is recorded with the actor, the section and the
  change (`ash_paper_trail`, or a resource of the product's own), and a journal
  screen reads it.

The shell is a feature of its own in `product/features/`, ahead of the first admin screen.

## Quality harness

The owner of a project on this stack watches tests and behavior, not code. The
harness makes that enough: every class of mistake an agent makes turns the
**gate** red, and the agent fixes it before anyone sees it.

A rule reaches the code through four levers, strongest first: a **check** that
turns the gate red; a framework declaration that leaves one way to write the
thing (an Ash action, a policy, a typed prop); the neighbour code the agent
copies; a line of text in `CLAUDE.md`. Text alone holds a rule in part: on one
project with a written rule for each, 38 timers bypassed the named scheduler,
`Repo` was called from 78 files, and 50 files passed 1000 lines. So each rule the
product depends on gets the strongest lever that can hold it, and a rule a
script can detect becomes a check.

- **One gate.** `bin/gate` holds the table of every check below: what it runs, the
  files that call for it, the steps it waits for. `mix precommit` is all of them
  (`bin/gate --all`), once per merge; `bin/gate` alone runs what the diff can break
  and says why, and an unknown kind of file runs everything. The script chooses, so
  no check is skipped by an agent in a hurry. The checks run side by side and all
  the failures come at once: agents wait for commands more than they write code, and
  a gate that stops at its first failure costs one full run per mistake. Green gate
  is the definition of done for every change. The branch takes the main branch in,
  passes `mix precommit`, and the main branch takes it by fast-forward, unchecked:
  it is the same code.
- **Contract.** `live_vue_contract` types the boundary between LiveView and Vue
  from the TypeScript side: `defineProps<T>()` for props, `useLiveEvents<T>()`
  for what `pushEvent` sends and what `handle_event` replies. A `<.vue>` tag
  that drifts from its component fails `mix compile`; a nested key, a payload or
  a reply that drifts fails the test that renders or pushes it. Its coverage
  report at the end of `mix test` names the components and events no test
  exercised. Acts are typed by `ash_live_vue`, and with `types:` in its config the
  contract compares what an act answers with the type its page was promised.
  `strict: true`, the contract committed, every `pushEvent` of a screen's own through
  `useLiveEvents`. `bin/test-partitioned` splits `mix test` into `--partitions`, a
  BEAM and a database each, and ends with `mix live_vue_contract.coverage`, which
  merges them into one report.
- **Typed client.** `tsconfig.json` with `strict: true`, every `.vue` file with
  `<script setup lang="ts">`. Logic a component computes on the client
  (formatting, sorting, a game rule) lives in a plain `.ts` module with a vitest
  test beside it.
- **Client lint**, configs in `templates/lint/`: oxlint for JS and TS
  correctness; oxlint type-aware for promises and exhaustive switches in `.ts`;
  ESLint for what those skip, the Vue template, its accessibility, and the same
  type rules for `<script>` in `.vue`; Stylelint for invalid CSS and `@apply`;
  knip for dead files, exports and dependencies; dependency-cruiser for import
  cycles and the `components/ui` → product direction. The rule that pays first
  is `no-floating-promises`: an unawaited `pushEvent` drops its rejection
  silently.
- **Design lint**, in the same ESLint run: `@shadcn/lint` (an exact version, it is
  young) for classes that restyle a part, colours outside the tokens and values in
  brackets; `vue/no-restricted-syntax` for bare `button`, `input`, `textarea`,
  `select`, `dialog` and for spacing outside the short row of steps. Every message
  names what to write instead. Vitest holds the rest: 4.5 to 1 for each text on its
  ground in every look and theme, a look of the product's own, a `.sample.ts` for every screen, every part on
  `/dev/ui`, no height or white text of the CLI's left in a part.
- **Architecture checks.** `credo --strict` with the project checks in
  `templates/credo/checks/`: `Repo` called only from the files `.credo.exs`
  lists with a reason; `authorize?: false` likewise, since a call without the
  actor skips the policies the screen obeys; every Ash domain declaring its
  boundary with an explicit `exports` list (its facade and what others use,
  never `:all`); 600 lines per file for Elixir and the client alike, with the
  files past 570 named by the gate, and an exception listed in `excluded` with
  its reason. `boundary` declares the domain graph: each domain names the
  domains it calls, the core never calls the web layer, and an undeclared call or
  a cycle is a compiler warning, so the gate fails on it. Both start on day one:
  added to a project after its first eight slices, `boundary` found 158
  undeclared calls between domains and two cycles. A mix task belongs to its
  domain, `use Boundary, classify_to: <Domain>`; a tooling task is
  `use Boundary, top_level?: true, deps: []`. Code that must not reach the
  release (dev routes, demo data, dev tasks) lives in `dev/`, compiled in dev
  and test only.
- **Security.** The gate runs `sobelow`, `mix hex.audit` and `mix deps.audit`.
  An accepted advisory goes into `hex: [ignore_advisories: [...]]` in
  `mix.exs` with its CVE and a comment saying why it does not reach the
  application; a sobelow false positive is silenced in place with
  `# sobelow_skip` and its reason.
- **Test seams.** A test waits for another process with `eventually/2`, never
  `Process.sleep`. External HTTP goes through Req with options from config,
  and `config/test.exs` plugs `Req.Test`; other side effects (shell, OS, bots)
  sit behind a behaviour chosen in config with an in-memory fake for tests.
- **Eyes.** Playwright and `bin/shot.mjs` screenshot any page as any user,
  through the `/dev/login/:name` route that exists only in dev. An agent checks a
  screen by looking at the screenshot, not by reading the template. Before that
  `bin/walk` names what a browser can measure: overflow, cut text, small targets,
  axe-core, console errors.
- **Project instructions** are a hand-written `CLAUDE.md`: the product glossary
  (the words the owner uses ↔ module and route names), the gate, how to look at a
  screen, and pointers to `docs/`. `AGENTS.md` is a symlink to it, for other
  agents. UsageRules writes only skills; the Phoenix and LiveVue rules phx.new
  puts in `AGENTS.md` arrive through them.
- **Skill reminders.** A `PreToolUse` hook names the skill to load when an edit
  touches an Ash resource or a Vue file. A line in `CLAUDE.md` saying the same
  is forgotten by the tenth edit; the hook arrives at the edit.

## Deployment

The release is a Docker image, built and published by CI from
`templates/deploy/image.yml`: on each push to the main branch it builds the
image, runs its migrations and boots it against a throwaway PostgreSQL, checks
`/health`, and pushes it. CI is where the image is proved: a local build
depends on the network to Hex, npm and the base image registry, and fails there
more often than on the code.

- Images are tagged with the Git SHA. `latest` is a convenience alias, never what
  a running service is pinned to.
- Builds run from a pushed commit: a SHA that exists only on one machine cannot
  be reproduced or rolled back to.
- The healthcheck needs a `/health` plug in the endpoint, ahead of the whole
  stack and without a database call, and `curl` in the runner image.
- Required runtime variables fail the deploy when unset (`${VAR:?}` in a stack
  file, a required secret in a manifest), so a misconfigured release never boots
  half-configured.

`product/architecture.md` picks the runtime profile; each is a policy choice,
and a runtime outside the three is a Deviation there.

- **Swarm**, the default: `deploy/stack.yml` and the `Makefile` from
  `templates/deploy/`. Updates run `order: start-first` with the healthcheck
  and `failure_action: rollback`, so a failed release never takes the service
  down. A panel that consumes stack files can deploy it, and so can
  `DOCKER_HOST=ssh://host docker stack deploy`.
- **Kubernetes**, when the organisation runs a cluster: the artefact takes the
  shape the cluster's owners use (plain manifests, a Helm chart, a GitOps
  repository), with readiness and liveness probes on `/health` and a rolling
  update. `product/architecture.md` names the owners and where their conventions
  are written; with the conventions unknown, `product/questions.md` asks the owners and the artefact waits for the answer.
- **Native**: a release outside a container, a `systemd --user` service for a
  desktop-integrated product for example, configured and verified per
  `NATIVE_RUNTIME.md`. It has no image, so the image workflow stays out.
