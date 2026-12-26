---
name: ash-bootstrap
description: Build the Phoenix + Ash + LiveVue target described by a finished product/ analysis directory, verify it to a running release, write the handoff, and stop.
argument-hint: "[path/to/product/]"
disable-model-invocation: true
---

# Bootstrap the target project

`<skill-dir>` below is the directory holding this file (Claude Code also exposes it as `${CLAUDE_SKILL_DIR}`); `<skills-root>` is its parent, where the sibling skills live.

The input is the analysis directory `product/` written by `/replatform-to-ash` or `/new-ash-project`: at `$ARGUMENTS`, else `./product/`, else `../product/`. Its `README.md` holds the metadata naming the target application and path; its `architecture.md`, Runtime and deployment names the runtime. Running this skill is the user's confirmation of the analysis. With no analysis, stop and name the two skills that write one.

`product/architecture.md`, **Deviations** is the one list of places where this product leaves `STACK_POLICY.md` (the runtime, the UI layer, a dependency). A step a deviation covers is replaced by what the deviation names, and the handoff says which steps changed and why.

The Progress block in `product/README.md` is the progress record: tick a bootstrap item the moment it finishes. A rerun continues from the first unticked item after confirming the recorded state against the filesystem, in the existing target directory.

Reference for the whole run, in `<skill-dir>/references/`:

- `STACK_POLICY.md`: the stack and its rules;
- `ASH_FEATURES.md`: installer grammar, feature keys, when to select each;
- `INSTALLER_DEFECTS.md`: known defects with workarounds, all applied in the starter; they matter for packages installed on top of it and for a starter refresh;
- `NATIVE_RUNTIME.md`: configuration and verification for a release that runs outside a container, read when `product/architecture.md` names such a runtime;
- `STARTER.md`: what the starter contains and how it is refreshed;
- `MANUAL_BOOTSTRAP.md`: generators and harness by hand, for a replaced UI layer and for a starter refresh.

Long command output goes to files in the scratchpad, and only the lines that matter come back into context. Write the scratchpad path literally in each redirect, or put a multi-step check in a script file there and run it: the shell guard blocks redirects to `$VAR` paths.

## B0. Toolchain

```bash
elixir --version; mix --version; node --version; npm --version; git --version
docker info >/dev/null 2>&1 && echo "docker: ok" || echo "docker: unavailable"
pg_isready -h 127.0.0.1 -p 5432 || echo "postgres: no server on 5432"
```

Git missing: stop and report. Elixir or Node missing: `bin/new-app` installs the starter's toolchain (`starter/mise.toml`) with mise, Erlang precompiled on Linux (`MISE_ERLANG_PRECOMPILED_OS=ubuntu-22.04`, about 7 s for all three tools; a source build needs a C compiler and takes 10+ minutes). Without mise, ask the user to run `curl https://mise.run | sh`. A minimal Debian or Ubuntu needs `libatomic1` for Node and a C compiler (`build-essential`) for `picosat_elixir`, the SAT solver Ash policies need. Docker missing: continue, and the handoff records which checks this blocks. PostgreSQL needs a reachable server, not only a client: an inactive system service and a running `postgres` container are both common, and `docker ps` finds the second. With neither, start one: `docker run -d --name pg -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust postgres`. Versions and the server used go into the metadata in `product/README.md`.

## B1. Create from the starter

Fill `product/architecture.md`, Target dependencies from `ASH_FEATURES.md`: every optional feature cites the analysis file and heading whose behavior requires it, so the section stands as the justification list.

The project starts as a copy of `<skill-dir>/starter/`, a verified Phoenix + Ash + LiveVue project with every `INSTALLER_DEFECTS.md` workaround applied, the component layer, the whole quality harness, `/health`, `bin/shot.mjs`, `bin/verify` and a Dockerfile, at locked versions (`mix.lock`, `package-lock.json`). Its contents: `STARTER.md`.

```bash
<skill-dir>/bin/new-app <target path from the metadata>
```

It renames the app, generates secrets, picks free dev ports (printed; `PORT` and `VITE_PORT` override them), fetches deps (retrying through a local proxy when hex.pm is unreachable), creates the dev database, builds assets and makes the first commit. The first project of a starter version compiles the deps for dev and test (about four minutes) and keeps them, with `node_modules`, in a warm cache (`~/.cache/ash-bootstrap/<key>`, the key being the lock files and toolchain versions); every later one copies it and takes about ten seconds. `bin/verify` fills and uses the prod layer of the same cache the same way. The `CLAUDE.md` template lands at the root for B2, with `AGENTS.md` a symlink to it. `.rift.toml`, `.up.toml` and `mise.toml` serve rift, up and mise and are inert without them; `bin/copy` makes a `git worktree` a working copy with its own ports and databases. A failure prints the step and the tail of `log/new-app.log`. Record the command in `product/architecture.md`, Bootstrap command.

Then install the Target dependencies the starter lacks (the starter has ash, ash_phoenix, ash_postgres, ash_oban, oban_web, usage_rules, live_vue, ash_live_vue): one `mix igniter.install <packages> --yes` with the packages from `ASH_FEATURES.md`, then `mix compile` and `mix ash.codegen --check`. Only here do `INSTALLER_DEFECTS.md` entries still apply: read the ones naming the installed packages. Each new Ash domain gets `use Boundary, deps: [<the domains it calls>], exports: [<its facade and what others use>]`: never `:all`, the credo check rejects it. The sign-in by email and password is not installed this way: the command below adds it. Mail is the `swoosh` feature: the starter has no `Mailer`.

With a sign-in by email and password in `product/access.md`:

```bash
<skill-dir>/bin/add-login <target path> --registration open|closed --lang <the language of the product>
```

`open` when anybody may make an account, `closed` when only people whom the owner adds. `access.md` says which; when it does not, ask the user: the command has no default, since a registration nobody asked about is open to the world. It adds the pages `/sign-in`, `/register` (`open` only) and `/account` on the parts of the kit, the `User` and `Token` resources with their migration, `/dev/login/:name`, the tests and the packages at tested versions, and it prints how the first person gets in: that goes into the handoff. Another language than `en` and `ru` leaves English words in `assets/vue/login-words.ts`: translate that file. For another strategy (a magic link, a provider) run the command first when there is a password too, then add the strategy by the guide of `ash_authentication`.

A Deviation that replaces the UI layer leaves the starter: follow `references/MANUAL_BOOTSTRAP.md` for B1–B3 instead, and the handoff says so.

## B2. Project knowledge

`MIX_ENV=test mix usage_rules.sync --yes`: picks up the skills of the packages B1 added. From then on `mix precommit` does it, in the same env.

Fill `CLAUDE.md` (`new-app` put `<skill-dir>/templates/claude/CLAUDE.md` there), every `<...>` filled from the analysis: the glossary from `product/README.md`, the source path for a replatform; the template comment goes. `AGENTS.md` is a symlink to it: edit only `CLAUDE.md`. The starter already has `.claude/hooks/skill-reminder.sh` and `.claude/settings.json`.

Copy `<skill-dir>/templates/NEXT_SLICE_SKILL.md` to `.claude/skills/next-slice/SKILL.md`. Replace `<SOURCE_PATH>` with the source checkout's absolute path; for a new product, delete the paragraphs and list items about the source: `<SOURCE_PATH>`, source defects, `docs/notes/screens/`. Without authentication in `product/access.md`, delete the `--as` and dev-login mentions from `CLAUDE.md`.

The starter carries the design kit: the parts an application needs, two sample looks, `/dev/ui` (`docs/ui.md` in the target). Add only the parts the first feature in `product/features/` (the one with a `plan`) needs beyond the kit, as `docs/ui.md`, "A new part" says.

Then give the product a look of its own, as `docs/ui.md`, "The look" says; a product does not stay on a sample, and `looks.test.ts` is red until it has its own. The idea is in `product/ui.md`, "The look"; empty there, find it by the questions now. Write the main screen of the first feature as its Vue component with its `.sample.ts`, no LiveView yet; draw three looks; give the owner the link `http://localhost:<PORT>/dev/ui?compare` with a line on each idea, and wait for the name. Nobody to ask: choose, and write the choice with the two others to `product/questions.md` as a `decision-to-confirm`. Delete the looks and fonts not chosen, the samples too, and write the chosen idea to `product/ui.md`.

## B3. Product-specific harness

The harness itself is in the starter and was proven when the starter was built (`STARTER.md`): each part turned red on its planted mistake. Per project only:

1. **Dev login.** `add-login` brought it: `GET /dev/login/:name` finds or creates `<name>@example.com` and signs them in. A product with roles or a required field sets them there (`dev/<app>_web/dev_login_controller.ex`), and one with another strategy only writes the same route by hand under the `dev_routes` scope. Check: `node bin/shot.mjs /account out.png --as alice`; read the image.
2. **Ports.** `config/runtime.exs`, `config/dev.exs`, `assets/vite.config.mjs`, `bin/shot.mjs` and `bin/walk` carry the dev ports `new-app` picked. A product port from `product/architecture.md` (a release on a fixed port) goes into `.env.example` and the runtime artefact, not into these defaults.

## B4. Verify

`bin/verify` runs the gate (`mix precommit`), the prod asset build and compile, and boots the release against a scratch database until `/health` answers 200; `bin/verify --docker` adds the image build (run it in the background: about ten minutes). Its summary is the verdict for the rows it covers; a FAIL line names its log, where the gate names each failed check. Its release boot is a daemon, not the product's runtime: that row takes the runtime's own check (for native, the `systemd-run` check in `NATIVE_RUNTIME.md`). With another project's databases of the same name on the server, run everything with `PGPORT` pointing at a separate PostgreSQL.

Run every other row of the Verification table in `<skill-dir>/templates/HANDOFF.md`, top to bottom, with the commands it lists, and record each verdict: passed, failed, or not verified with the reason. Where a dependency version was overridden or a security advisory forced an upgrade, exercise the affected code path at runtime: an override compiles cleanly and still breaks an HTTP adapter. A local image build that fails fetching from Hex, npm or the base image registry is `not verified: network`, with the failing line; the CI workflow is that row's check once the repository has a remote.

The deployment artefact follows the runtime profile in `product/architecture.md`, Runtime and deployment (`STACK_POLICY.md`, "Deployment"):

- Swarm and Kubernetes: `templates/deploy/image.yml` to `.github/workflows/image.yml`, `<APP>` filled, and every variable `config/runtime.exs` requires added to its `env` with a throwaway value. A registry other than GHCR replaces the image name and the login step.
- Swarm: `templates/deploy/stack.yml` to `deploy/stack.yml` and `templates/deploy/Makefile` to the project root, `<APP>` and `<REGISTRY>` replaced with the values from `product/architecture.md`, every runtime variable from `.env.example` carried into the stack file, required ones with `:?`. A registry it leaves unknown stays as the literal `<REGISTRY>` placeholder and goes into `product/questions.md`.
- Kubernetes: the artefact in the shape `product/architecture.md` records for the organisation's cluster, under `deploy/`, with readiness and liveness probes on `/health`, a rolling update, and the required variables as required secrets. Conventions it leaves unknown: `deploy/` holds a `README.md` naming what the cluster's owners must answer, and the question goes into `product/questions.md`.
- Native: follow `<skill-dir>/references/NATIVE_RUNTIME.md`, including its config edits (`force_ssl`, the endpoint `url`, `ip` and `check_origin`), and delete the starter's `Dockerfile`, `.dockerignore` and `deploy/swarm/`; Swarm and Kubernetes delete `deploy/native/`. Its artefact goes into `deploy/` (a `systemd --user` unit, for example) with install steps in its header comment, and the release boots under it.

The bootstrap deploys nothing.

Commit the bootstrap on top of the starter's first commit:

```bash
git add -A && git commit -m "chore: bootstrap Phoenix + Ash + LiveVue target"
```

That revision is the target revision in the handoff.

## B5. Handoff and stop

Tick B0–B4 first, then copy the whole `product/` directory into the target as `docs/product/`, and the workspace `notes/` directory, when it exists, as `docs/notes/`; links inside `product/` are relative and survive the move. Write `docs/BOOTSTRAP_HANDOFF.md` from `<skill-dir>/templates/HANDOFF.md` with every field filled; the open-questions queue is `docs/product/questions.md`, each entry stating what it blocks, and "Agent decisions to confirm" lists the `Q-<slug>` entries of kind `decision-to-confirm`. Tick B5 in both `docs/product/README.md` and the workspace `product/README.md`. Commit:

```bash
git add docs && git commit -m "docs: product analysis and bootstrap handoff"
```

An installation obstacle that any project on this stack would hit, independent of this product's own dependencies, is a candidate for `INSTALLER_DEFECTS.md` and for a fix in `starter/` (an obstacle the starter could have avoided is a starter fix first); a known entry that reproduced or stopped reproducing is an update to its version line. Put each candidate to the user as its own question, separate from the final report, with the exact entry (symptom, versions, workaround, how to verify); the skill changes only on their acceptance.

End here. Tell the user to start a new Claude Code session from the target root and run `/next-slice`: the restart is what loads the generated project instructions and skills as context. With authentication, give them the dev login, `http://localhost:<PORT>/dev/login/<name>` with the port `new-app` printed, so they can open any screen as any user while `mix phx.server` runs.
