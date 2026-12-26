---
name: new-ash-project
description: Interview me about a new product and write the product/ analysis directory that /ash-bootstrap builds the Ash project from.
argument-hint: "[app-name]"
disable-model-invocation: true
---

# Design a new product for the Ash stack

`<skill-dir>` below is the directory holding this file (Claude Code also exposes it as `${CLAUDE_SKILL_DIR}`); `<skills-root>` is its parent, where the sibling skills live.

Run from the workspace directory where the project will live. The output is the directory `./product/`, copied from `<skills-root>/ash-bootstrap/templates/product/`: `README.md` is the entry point and the progress record, each topic is its own file, the work is `features/<area>.yml`, decisions are records in `decisions/`. Each file's template text says what goes in it.

If `./product/` exists with unticked analysis items in `product/README.md`, continue from the first of them.

Load the `grilling` skill when your agent has it; without it, interview the same way: one question at a time, each with your recommended answer and the reason, following each branch until it is resolved. The design tree follows the files in this order: `README.md` purpose, glossary and actors; `scenarios.md`; `domain.md` (model, then rules); `access.md`; `background.md`; `integrations.md`; `ui.md`; `architecture.md` target architecture with its runtime profile (Swarm, Kubernetes, native); `features/`, the first feature with its full `plan`. The first round opens with the application name (`$ARGUMENTS` when given, normalized to lowercase snake_case) and the product's purpose; each later file's questions enter the frontier once the files it depends on are settled.

With a sign-in, `access.md` always asks who may register: anybody, or only people whom the owner adds. Recommend the second for a tool of one team or family and the first for a public product, and record the owner's word: the bootstrap passes it on as `--registration open|closed`.

Recommended answers follow `<skills-root>/ash-bootstrap/references/STACK_POLICY.md`; the stack is settled, the product is what the interview designs. Where the product contradicts a policy default (a runtime that cannot be a container, a client that cannot run the frontend), the contradiction is a frontier question with the policy as the recommended answer, and the decision lands in `product/architecture.md`, Deviations with its reason and evidence, one line of it in `product/README.md`, Deviations, and a record in `product/decisions/`. A constraint without evidence yet (an old device nobody has tried) becomes a check for the user to run, recorded in `product/questions.md`, and the policy default stands until it comes back.

The look of the product is a branch of `ui.md`, not a default: read "The look" in `<skills-root>/ash-bootstrap/starter/docs/ui.md` and ask its questions about the light, the hands, the tool used before, the material. Then offer three ideas of your own from three different answers, each as **Like**, **Mood**, **Remembered**, **Never**, and say which you would take and why. They are words here; the owner compares them drawn on the main screen at the bootstrap. With no opinion from the owner, take yours and record it in `product/questions.md` as a `decision-to-confirm`.

## Write as the frontier settles

Copy the template directory to `./product/` before the first round and fill the metadata in `product/README.md`: origin `new product`, target application, target path `./<app>`. Delete `product/migration.md`: a new product has no data to move. Write a file the moment its subtree of the frontier is settled, append ` — done` to its top heading, and tick the progress items in `product/README.md` as their files complete. The directory grows during the interview; a decision lands in it in the round it is made: an owner's decision as a record in `product/decisions/`, an open point as a `### Q-<slug>` entry in `product/questions.md`. Fact-finding that outgrows a file goes to `notes/` beside `product/`.

Feasibility reads `Not applicable: new product.`, naming the owner and the maintainers. `architecture.md` sections Target dependencies and Bootstrap command belong to the bootstrap.

The features come last: one `features/<area>.yml` per area in build order (format in `features/README.md`), each feature pointing at its scenario, and the Areas table in `product/README.md` listing every area file. The first feature is agreed with the user and carries its full `plan`.

## Done

`product/README.md` is ready when the frontier is empty, every applicable file is written and marked done, every area has its features file and its row in Areas, every open point is in `questions.md`, analysis items A0–A4 are ticked, and the user has confirmed the shared understanding. Then tell the user to run `/ash-bootstrap`, here or in a fresh session.
