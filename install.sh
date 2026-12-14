#!/usr/bin/env bash
# ash-skills: everything a clean Linux machine needs, in one command, for any coding agent
# that reads SKILL.md skills (Claude Code, Codex, OpenCode, Gemini CLI, Cursor, ...).
#
#   curl -fsSL https://raw.githubusercontent.com/Egorrko/ash-skills/main/install.sh | bash
#
# 1. checks git;  2. clones or updates the repo in ~/.local/share/ash-skills and links its
# skills into ~/.agents/skills and ~/.claude/skills;  3. installs mise when it is missing;
# 4. installs Erlang, Elixir and Node at the starter's versions (Erlang precompiled, ~7 s);
# 5. finds PostgreSQL on 5432, or starts it in Docker as the container ash-pg;
# 6. fills the warm cache of compiled dependencies (~4 min once), so every new project
#    takes about 10 s.
# Rerunning it is safe and updates the skills: each step skips what is already there.
#
# ASH_SKILLS_DIR=<checkout>   use this checkout instead of cloning
# ASH_SKILLS_NO_WARM=1        skip step 6
# ASH_SKILLS_NO_DOCKER=1      never start a PostgreSQL container
set -euo pipefail

say() { printf '\n\033[1m→ %s\033[0m\n' "$*"; }
die() { printf '\n\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

[[ $(uname -s) == Linux ]] || die "Linux only for now: bin/new-app uses GNU tools (ss, sed -i, cp --reflink). macOS is not supported yet."

say "1/6 git and a C compiler"
command -v git >/dev/null || die "git is missing: install it with your package manager and rerun."
# picosat_elixir (Ash policies' SAT solver) is a NIF built from C source
command -v cc >/dev/null || die "no C compiler (cc), needed for one native dependency: sudo apt install build-essential (Debian/Ubuntu), sudo dnf install gcc make (Fedora), sudo pacman -S base-devel (Arch), then rerun."
echo "ok"

say "2/6 skills"
skills_dir=${ASH_SKILLS_DIR:-$HOME/.local/share/ash-skills}
if [[ -n ${ASH_SKILLS_DIR:-} ]]; then
  echo "checkout: $skills_dir"
elif [[ -d $skills_dir/.git ]]; then
  git -C "$skills_dir" pull --ff-only -q && echo "updated $skills_dir"
else
  git clone -q --depth 1 https://github.com/Egorrko/ash-skills "$skills_dir" && echo "cloned to $skills_dir"
fi
# the open location most agents read, plus Claude Code's own unless the plugin is installed
targets=("$HOME/.agents/skills")
if [[ -d $HOME/.claude ]] && ! grep -q '"ash-skills@' "$HOME/.claude/plugins/installed_plugins.json" 2>/dev/null; then
  targets+=("$HOME/.claude/skills")
fi
for t in "${targets[@]}"; do
  mkdir -p "$t"
  for skill in "$skills_dir"/skills/*/; do
    name=$(basename "$skill"); link="$t/$name"
    if [[ -e $link && ! -L $link ]]; then echo "  $link exists and is not ours: left as is"; continue; fi
    ln -sfn "${skill%/}" "$link"
  done
  echo "linked into $t"
done
echo "The interview uses a grilling skill when the agent has one (npx skills add mattpocock/skills); without it, the skill interviews the same way."

say "3/6 mise"
export PATH="$HOME/.local/bin:$PATH"
if ! command -v mise >/dev/null; then
  curl -fsSL https://mise.run | sh
  echo 'mise is in ~/.local/bin; add  eval "$(~/.local/bin/mise activate bash)"  (or zsh) to your shell rc.'
fi
mise --version
starter="$skills_dir/skills/ash-bootstrap/starter"
[[ -f $starter/mise.toml ]] || die "no starter in $starter"

say "4/6 Erlang, Elixir, Node ($starter/mise.toml)"
# precompiled Erlang from builds.hex.pm; without it mise builds from source (C compiler, 10+ min)
export MISE_ERLANG_PRECOMPILED_OS=${MISE_ERLANG_PRECOMPILED_OS:-ubuntu-22.04}
(cd "$starter" && mise trust -q && mise install)
eval "$(cd "$starter" && mise env -s bash)"
elixir --version | tail -1
node --version | grep -q . || die "node does not start; a minimal Debian/Ubuntu needs libatomic1: sudo apt install libatomic1"

say "5/6 PostgreSQL"
pg_up() { (exec 3<>/dev/tcp/127.0.0.1/5432) 2>/dev/null; }
if pg_up; then
  echo "a server answers on 127.0.0.1:5432"
elif [[ -z ${ASH_SKILLS_NO_DOCKER:-} ]] && command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  docker start ash-pg >/dev/null 2>&1 ||
    docker run -d --name ash-pg --restart unless-stopped -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust postgres >/dev/null
  for _ in $(seq 1 30); do pg_up && break; sleep 1; done
  pg_up && echo "started the container ash-pg on 5432 (user postgres, no password)" || die "ash-pg did not come up: docker logs ash-pg"
else
  echo "no PostgreSQL on 5432 and no Docker: install PostgreSQL (user postgres, password postgres, or trust auth) before /ash-bootstrap."
fi

say "6/6 warm cache of compiled dependencies"
if [[ -n ${ASH_SKILLS_NO_WARM:-} ]]; then
  echo "skipped (ASH_SKILLS_NO_WARM): the first project will take ~4 min instead of ~10 s"
else
  "$skills_dir/skills/ash-bootstrap/bin/new-app" --warm
fi

cat <<'EOF'

✓ ready. Start a product in an empty workspace with your agent:

    mkdir -p ~/work/myapp && cd ~/work/myapp      (then start the agent there)

  and ask it to run the skill new-ash-project for "myapp" (Claude Code: /new-ash-project myapp).
  Moving an existing app instead: clone it into ~/work/myapp/source, start the agent there,
  and run replatform-to-ash. Each skill names the next one: ash-bootstrap, then next-slice
  inside the new project.
EOF
