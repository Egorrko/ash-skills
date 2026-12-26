# Manual bootstrap: generators and the harness by hand

`<skill-dir>` is the ash-bootstrap skill directory, the parent of this file's `references/`.

The path `SKILL.md` B1–B3 replaces with the starter. Two cases still use it: a Deviation in `product/architecture.md` that replaces the UI layer (the starter is LiveVue-only), and a starter refresh (`STARTER.md`). Each step is checked as written; `INSTALLER_DEFECTS.md` applies to every generator run.

## M1. Select and install

Fill `product/architecture.md`, Target dependencies from `ASH_FEATURES.md`: every optional feature cites the analysis file and heading whose behavior requires it, so the section stands as the justification list.

Build the command from the installer grammar, confirm it against `mix help igniter.new` and each installer's help, and record it in `product/architecture.md`, Bootstrap command before running it. Create the target at the path in the metadata. Then run the LiveVue installer, unless a Deviation replaces the UI layer, then the remaining installers. Re-read `INSTALLER_DEFECTS.md` before the asset setup: several entries bite there rather than at project creation.

Then take out what the generators add and the stack leaves out (`STACK_POLICY.md`, "Foundation" and "Component layer"):

- SSR: `config :live_vue, ssr: false`, no `ssr_module` in `config/dev.exs` and `config/prod.exs`, `assets/js/server.js` and the second `vite build --ssr` in `assets.build`/`assets.deploy` deleted, the QuickBEAM child out of `application.ex` and `quickbeam` out of deps.
- daisyUI: the package, the `@plugin "daisyui…"` blocks in `app.css`, `theme_toggle` and the theme script in the layouts; `core_components.ex` keeps flash, icon and error translation, restyled on the shadcn tokens.
- Mail: `swoosh`, `lib/<app>/mailer.ex`, the `Mailer` config in every config file and `/dev/mailbox` in the router, unless Target dependencies selects `swoosh`.

Check: `mix compile` and `MIX_ENV=prod mix assets.build` pass, and `grep -rn -e daisyui -e Swoosh -e QuickBEAM config lib assets package.json` finds nothing.

## M2. Project knowledge

After the final dependency is installed, add the `usage_rules` project config from `<skill-dir>/templates/usage_rules.exs` to `mix.exs`, make the dependency `only: [:dev, :test]`, then:

```bash
MIX_ENV=test mix usage_rules.sync --yes
```

The composed skills land in `.claude/skills/`, and no rules file appears: Claude Code reads `CLAUDE.md`, written next.

Write `CLAUDE.md` from `<skill-dir>/templates/claude/CLAUDE.md`, every `<...>` filled from the analysis: the glossary from `product/README.md`, the source path for a replatform. Then `ln -s CLAUDE.md AGENTS.md`: other agents read the same rules, and phx.new's own `AGENTS.md` goes, since its Phoenix rules arrive through the `phoenix-framework` skill. Copy `templates/claude/hooks/skill-reminder.sh` (executable) and `templates/claude/settings.json` into the target's `.claude/`. Check: `echo '{"tool_input":{"file_path":"'$PWD'/assets/vue/x.vue"}}' | .claude/hooks/skill-reminder.sh` names `live-vue`.

With the UI layer replaced by a Deviation, the component layer below is replaced too: the `live-vue` skill leaves the `usage_rules` config and the hook, and the root layout and base stylesheet follow the client constraints in `product/ui.md`. Otherwise install the component layer from `STACK_POLICY.md` by hand, since shadcn-vue's own init refuses a Phoenix project (`INSTALLER_DEFECTS.md`):

1. `npm install reka-ui class-variance-authority clsx tailwind-merge tw-animate-css @lucide/vue @vueuse/core`
2. From `<skill-dir>/starter/`, with `AppTemplate` and `app_template` renamed: `components.json`, `docs/ui.md`, `assets/lib/utils.ts`, `assets/fonts/`, `assets/css/tokens.css`, `assets/css/looks/`, `assets/css/fonts/`, `assets/css/looks.test.ts`, `assets/components/ui/`, `assets/vue/dev/`, `assets/vue/samples.test.ts`, `dev/app_template_web/ui_controller.ex`, `bin/walk`, `bin/font`; `npm install -D -E colorjs.io`, `npm install -D axe-core`.
3. In `tsconfig.json` map `@/*` to `./assets/*`.
4. In `assets/css/app.css`: `@import "tw-animate-css";` after the tailwind import, `@source "../components";` and `@source "../lib";` beside the other `@source` lines (phx.new imports tailwind with `source(none)`, so the shadcn primitives are not scanned otherwise), the `@import` lines of `tokens.css` and the looks, and the `@layer base` block of the starter's `app.css`. The looks hang their dark values off `[data-theme=dark]`, which phx.new already defines.
5. The look on the page: `config :<app>, look:` in `config/config.exs`, `look/1` and `preview/2` of the starter's `layouts.ex`, `data-look` and `data-theme` on `<html>` in the root layout, the routes `/dev/ui` and `/dev/ui/pages` under `dev_routes`, the `import.meta.glob` lines of the starter's `assets/vue/index.ts`.
6. The parts the first feature in `product/features/` needs beyond the kit, as `docs/ui.md` says. The check: `/dev/ui` shows the parts in both looks, `grep -r 'from "cn"' assets/components` finds nothing (`INSTALLER_DEFECTS.md`), and `MIX_ENV=prod mix assets.build` passes.

Let a second copy of the project run its dev server beside the first, since parallel sessions each work in their own copy: `config/dev.exs` reads `VITE_PORT` (default 5173) into LiveVue's `vite_host`; `assets/vite.config.mjs` takes `server.port` from `VITE_PORT` with `strictPort: true` and allows `http://localhost:${PORT ?? 4000}` in `server.cors`. Check: `PORT=4011 VITE_PORT=5183 mix phx.server` serves `/` with its assets while another server holds 4000 and 5173.

Copy `<skill-dir>/templates/NEXT_SLICE_SKILL.md` to `.claude/skills/next-slice/SKILL.md` in the target. Replace `<SOURCE_PATH>` with the source checkout's absolute path; for a new product, delete the paragraphs that name it. With the UI layer replaced, its LiveVue wording names the replacement.

## M3. Quality harness

The harness in `STACK_POLICY.md`, "Quality harness", installed and proven: each part ends on a check that plants the mistake it exists for and watches the gate go red. A part a Deviation removes (no Vue layer, no contract) is skipped and the handoff says so.

1. **Contract.** The `live_vue` and `live_vue_contract` lines of the starter's `mix.exs` in deps (both from GitHub, `STACK_POLICY.md`); `compilers: [:live_vue_contract, :phoenix_live_view] ++ Mix.compilers()` in `project/0`; in the `html_helpers` of `lib/<app>_web.ex`, `use LiveVueContract` replaces `use LiveVue` and `use LiveVue.Components`; `config :live_vue_contract, strict: true` in `config/config.exs`; `LiveVueContract.Coverage.start()` above `ExUnit.start()` in `test/test_helper.exs`. Client side: `"live_vue_contract": "file:./deps/live_vue_contract"` in `package.json` dependencies, then `npm install` and `npm install -D vue-component-meta@<the installed vue-tsc version> vue-tsc typescript`. `mix compile` writes `assets/vue/contract.json`, which is committed. Check: a `<.vue>` tag given a prop its component does not declare fails `mix compile` naming it; `mix test` ends with the `live_vue_contract:` coverage line; revert.
   Screens on Ash actions (`ash_live_vue`): copy from the starter its deps line, `:ash_live_vue` at the end of `compilers`, `ash_live_vue: [out: ...]`, its config, the `ash_once_marks` migration and the `ash-who` meta tag. Check: an `act` naming an action the resource lacks fails `mix compile` with its line; revert.
2. **Typed client.** `"strict": true` in `tsconfig.json`. Check: `npx vue-tsc --noEmit` passes, and fails on a `const n: number = "x"` added to a component; revert.
3. **Client tests.** `npm install -D vitest jsdom`, a `vitest.config.mjs` that includes `assets/**/*.test.ts`, and a first test beside `assets/lib/utils.ts`. Check: `npx vitest run` passes.
4. **Client lint.** `npm install -D oxlint oxlint-tsgolint eslint @shadcn/lint@0.2.5 eslint-plugin-vue eslint-plugin-vuejs-accessibility vue-eslint-parser typescript-eslint stylelint stylelint-config-recommended postcss-html knip dependency-cruiser`. Copy every file of `<skill-dir>/templates/lint/`, dotfiles included, to the project root. Add the scripts to `package.json`:

   ```json
   "lint": "oxlint assets",
   "lint:types": "oxlint --type-aware -c .oxlintrc.types.json assets/js assets/lib assets/vue",
   "lint:vue": "eslint assets",
   "lint:css": "stylelint \"assets/**/*.{css,vue}\"",
   "knip": "knip --no-progress",
   "depcruise": "depcruise assets/js assets/vue --output-type err",
   "lint:all": "npm run -s lint && npm run -s lint:types && npm run -s lint:vue && npm run -s lint:css && npm run -s knip && npm run -s depcruise"
   ```

   The first run reports the installers' own output: each `@import` in `assets/css/app.css` moves above the first `@source` line, and each dependency knip calls unused is either imported somewhere or removed. Check: `npm run lint:all` exits 0, and turns red on each of these, reverted one by one: a bare `Promise.resolve()` statement in a `.vue` script, the same in a `.ts` module, an `@apply` in `app.css`, an exported function nothing imports, a `<Button class="h-11">`, a bare `<button>`, a `p-2.5` and a `bg-red-500` in a screen.
5. **Architecture checks.** `{:credo, "~> 1.7", only: [:dev, :test], runtime: false}` and `{:boundary, "~> 0.12", runtime: false}` in deps; `:boundary` first in `compilers`. Copy `templates/credo/credo.exs` to `.credo.exs` with `<app>` filled, and `templates/credo/checks/` to `credo/checks/`. Declare the boundaries:
   - `lib/<app>.ex`: `use Boundary, deps: [], exports: :all`;
   - `lib/<app>_web.ex`: `use Boundary, deps: [<App>], exports: [Endpoint]`;
   - `lib/<app>/application.ex`: `use Boundary, top_level?: true, deps: [<App>, <App>Web]`;
   - each Ash domain: `use Boundary, deps: [<the domains it calls>], exports: [<its facade and what others use>]`, never `:all`;
   - a mix task: `use Boundary, classify_to: <its domain>`, or `top_level?: true, deps: []` for a tooling one.

   The first `mix credo --strict` on generated code: fix each finding, or exclude the generated file in `.credo.exs` with the reason. Check: `mix credo --strict` and `mix compile --warnings-as-errors` pass, and each of these turns one of them red, reverted one by one: `<App>.Repo.all(...)` in a file under `lib/<app>/`, a domain without `use Boundary`, a reference from `lib/<app>/` to `<App>Web.Endpoint`.
6. **The gate.** Copy `starter/bin/gate` and `starter/bin/test-partitioned` to `bin/`, executable: the checks are the table in `bin/gate`, its `build` step before the tests for as long as the asset manifest defect in `INSTALLER_DEFECTS.md` reproduces. The `precommit` alias phx.new wrote becomes `["cmd bin/gate --all"]`. In `config/test.exs` a `MIX_TEST_PARTITION` gets its own database and its own `failures_manifest_path`, as in `starter/config/test.exs`. `usage_rules` is `only: [:dev, :test]`; `{:sobelow, "~> 0.19", only: [:dev, :test], runtime: false}` and `{:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false}` in deps, `.sobelow-conf` with `exit: "low"`. Check: `mix precommit` exits 0, and a mistake planted in a type, a test and a Credo rule at once is named by one run.
7. **Eyes.** `npm install -D playwright && npx playwright install chromium`; `<skill-dir>/templates/bin/shot.mjs` to `bin/shot.mjs`. With authentication in `product/access.md`, add the dev-only route `GET /dev/login/:name` under the `dev_routes` scope: it finds or creates the user with that name through the product's own Ash actions, signs them in the way the product's strategy does, and redirects to `return_to`. Check: `node bin/shot.mjs / out.png` and, with authentication, `--as` on a page that shows who is signed in; read both images. Then `bin/walk` ends with nothing to mend.

