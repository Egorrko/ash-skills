# Open questions

Remaining ambiguity, one `###` heading per question, so parallel edits add
and close questions without touching each other's lines. After the bootstrap
this file is the queue `next-slice` works through.

```markdown
### Q-<slug>

- blocks: <feature id from features/, or "nothing yet">
- kind: blocking | decision-to-confirm | note
- status: open | answered <date>: <answer>, <feature id it unblocked>
- check: <what would settle it: the owner's answer, a spike, a measurement>

<the question, with its evidence and the options>
```

- **blocking**: the owner's answer changes the code and the choice is the
  owner's (who sees and changes what, the data model, a new library or domain
  dependency, loosening a gate). The features it blocks wait.
- **decision-to-confirm**: a reasonable default exists and is cheap to change;
  the agent takes it, records the choice and the alternative under this
  heading, and the owner confirms or reverses it.
- **note**: nothing changes in code.

An action the owner takes outside the repository (a credential, an account, a
DNS record, access to a device) is a `blocking` entry whose heading reads
`### Q-<slug>: Owner action: <what>`.

A decision-to-confirm the agent took is listed by its `Q-<slug>` in the
handoff's "Agent decisions to confirm"; once the owner confirms, a lasting one
becomes a record in `decisions/`.

An answered question keeps its heading with the answer under it until the
features it blocked are done; then it moves to `history/`.
