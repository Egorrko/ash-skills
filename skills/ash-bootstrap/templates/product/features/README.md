# Features

The work registry: what the product does and what is left to build, one file
per area (`<area>.yml`). The order of areas is the Areas table in
`../README.md`; the order of features is their order in the file. It replaces a list of slices
inside the analysis: a feature is a vertical slice, user-visible from start to
finish, and the next one to build is the first `planned` entry in the area
being worked on. A request that arrives later (a new screen, a changed rule) is
added here, in the owner's words, before it is built. Admin screens are
features after the admin shell, which is a feature of its own ahead of the
first admin screen (`STACK_POLICY.md`, "Admin screens").

## Entry

```yaml
- id: invoice-export                 # latin, hyphenated, unique across the registry
  title: "Export invoices"           # in the owner's words
  scenario: scenarios.md#export-invoices   # the scenario it delivers
  status: planned                    # planned | in-progress | done
  acceptance: "An accountant downloads this month's invoices as CSV"   # how the owner sees it works
  notes: |                           # at most three lines; for done: the date and what it changed in the plan
    done 2027-01-12; CSV only, see decisions/0004-csv-export.md
```

The first feature to build (and the next one, once it is chosen) also carries
`plan`, written in full before its implementation session:

```yaml
  plan:
    start: "<what the user does first>"
    finish: "<what the user sees at the end>"
    resources: "<Ash resources and actions>"
    authorization: "<who may, who may not>"
    ui: "<route, LiveView, Vue components>"
    tests: "<tests and verification>"
    scope: "<what is out of this feature>"
```

`plan` goes when the feature is done. How a feature was built lives in its
commits, not here; a decision it needed is a record in `../decisions/`.

## Statuses

- `planned`: decided and not started.
- `in-progress`: a branch is working on it; one copy per feature.
- `done`: merged and green; `notes` carries the date.

A behavior that is not going to be built is not an entry: its verdict
(`drop`) stays in `../scenarios.md` with the evidence.
