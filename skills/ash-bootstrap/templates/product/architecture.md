# Target architecture

## Target dependencies (bootstrap; frozen after B5)

Filled by the bootstrap. For every optional feature from `ASH_FEATURES.md`:

### <Feature>

- Required by: <file>, <heading or behavior>
- Packages and installer argument:
- Configuration and migration work:

## Target architecture

Proposed Ash Domains, Resources, actions, policies, calculations, jobs,
LiveViews, and LiveVue component structure.

### Deviations

Every place this product leaves `STACK_POLICY.md`, one entry each: the policy
element, its replacement, the reason, and the **evidence**. Evidence is
something observed: a spike run on the device, a user agent with a
compatibility table, a measured limit, a deployment file. A constraint nobody
has checked yet goes to `questions.md` as an open question, with the check
that would settle it, and the policy default stands until then. `None.` is
the usual entry. `README.md`, Deviations repeats each entry in one line.

### Runtime and deployment

The runtime profile from `STACK_POLICY.md`, "Deployment": Swarm (the default),
Kubernetes on the organisation's cluster, or native, with the reason. Swarm and
Kubernetes: the registry and image name. Kubernetes: the cluster's owners and
where their conventions are written. Native: the artefact the bootstrap writes.
The database server the target needs. Each of these unknown: say so here, and it
becomes an entry in `questions.md`.

## Bootstrap command (bootstrap; frozen after B5)

Filled by the bootstrap: the exact command that created the target.
