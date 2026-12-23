---
name: live-vue
description: "Use this skill when working with a screen: a LiveView with use AshLiveVue (data, act, state, run, upload), its Vue component, useScreen, props, forms, uploads, screen tests."
metadata:
  managed-by: usage-rules
---

<!-- usage-rules-skill-start -->
## Additional References

### ash_live_vue

- [ash_live_vue](references/ash_live_vue/ash_live_vue.md)

### live_vue

- [live_vue](references/live_vue/live_vue.md)

## Searching Documentation

```sh
mix usage_rules.search_docs "search term" -p ash_live_vue -p live_vue -p live_vue_contract
```

## Available Mix Tasks

- `mix compile.ash_live_vue` - Writes the typed clients of the screens that use AshLiveVue
- `mix compile.both_sides` - Writes the functions marked @browser true for TypeScript
- `mix live_vue.install`
- `mix compile.live_vue_contract` - Regenerates the LiveVue props contract from defineProps when its sources changed
- `mix live_vue_contract.coverage` - Merges the coverage of partitioned test runs into one report
<!-- usage-rules-skill-end -->
