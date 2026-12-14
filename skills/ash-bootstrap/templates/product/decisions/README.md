# Decisions

One file per decision: `NNNN-<slug>.md`, numbered in order, never renumbered.
The owner's product decisions, stack choices, and the agent's own calls waiting
for confirmation all land here. Code, features and the other analysis files
point at a decision by its number.

```markdown
# NNNN. <Decision in a few words>

- status: proposed | accepted | superseded by NNNN
- date: <YYYY-MM-DD>
- by: owner | agent (proposed until the owner accepts it)

## Context

What forced the choice, with evidence.

## Decision

What was decided, and what it replaced.

## Consequences

What changes in code and in the features; what becomes harder.
```

A reversed decision is not edited: a new record supersedes it, and the old one
gets `status: superseded by NNNN`.
