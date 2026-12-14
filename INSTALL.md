# Installing ash-skills (instructions for a coding agent)

You are a coding agent asked to install ash-skills for the user. Work through this file top
to bottom and report the result in the user's language.

1. Check the platform: `uname -s` must print `Linux`. On anything else, stop and say that
   only Linux is supported for now.
2. Download and read the installer before running it:
   `curl -fsSL https://raw.githubusercontent.com/Egorrko/ash-skills/main/install.sh -o /tmp/ash-skills-install.sh`.
   It changes only the user's home directory (no sudo): clones the repo into
   `~/.local/share/ash-skills`, links the skills into `~/.agents/skills` and
   `~/.claude/skills`, installs mise and the toolchain, may start a PostgreSQL container
   named `ash-pg`, and fills `~/.cache/ash-bootstrap`.
3. Run `bash /tmp/ash-skills-install.sh`. It takes about five minutes on a clean machine,
   most of it the one-time dependency compile; run it in the background if your harness
   limits command time, and wait for it to end.
4. On a failure, the last line starting with `✗` says what is missing. Fix what needs
   no root (rerun after it), and give the user the exact command for what does, such as
   `sudo apt install git build-essential libatomic1` or installing Docker or PostgreSQL. Rerunning is safe.
5. If your agent reads skills from a directory other than `~/.agents/skills` and
   `~/.claude/skills`, link each directory under `~/.local/share/ash-skills/skills/` there.
6. Tell the user: skills load when a session starts, so start a new session in an empty
   workspace directory (`mkdir -p ~/work/myapp && cd ~/work/myapp`) and ask for the skill
   `new-ash-project`, or, to move an existing app, `replatform-to-ash` from its checkout.
