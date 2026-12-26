// Every screen has a sample beside it and draws itself on it, and every part of the kit is on
// /dev/ui: the page shows all there is (docs/ui.md).
import { mount } from "@vue/test-utils"
import { readFileSync, readdirSync } from "node:fs"
import { afterEach, expect, it, vi } from "vitest"
import { pages } from "../../knip"
import { sampleLive, screens } from "./dev/sample"

afterEach(() => vi.restoreAllMocks())

// the components that a LiveView names in v-component="..."
it.each(pages.filter(file => !file.startsWith("assets/vue/dev/")))("%s has a sample and draws itself on it", file => {
  const screen = screens.find(({ name }) => `assets/vue/${name}.vue` === file)
  if (!screen) {
    const name = file.split("/").at(-1)!.replace(".vue", "")
    throw new Error(`${file} has no sample. Write ${file.replace(".vue", ".sample.ts")} beside it, with its props by state:

  import type ${name} from "./${name}.vue"

  type Props = InstanceType<typeof ${name}>["$props"]
  export default { filled: { ... }, empty: { ... } } satisfies Record<string, Props>

/dev/ui shows each state (docs/ui.md).`)
  }
  expect(Object.keys(screen.states).length, "a sample has at least one state").toBeGreaterThan(0)
  for (const props of Object.values(screen.states)) {
    const warned = vi.spyOn(console, "warn").mockImplementation(() => {})
    const wrapper = mount(screen.component, { props, global: { provide: { _live_vue: sampleLive } } })
    expect(wrapper.text().length, "the screen draws nothing on its sample").toBeGreaterThan(0)
    expect(warned.mock.calls.filter(([words]) => String(words).includes("[Vue warn]"))).toEqual([])
    wrapper.unmount()
  }
})

it.each(readdirSync("assets/components/ui"))("the part %s is on /dev/ui", part => {
  const shown = readdirSync("assets/vue/dev").map(file => readFileSync(`assets/vue/dev/${file}`, "utf8")).join("")
  expect(shown, `show it in all its variants in assets/vue/dev/UiParts.vue`).toContain(`"@/components/ui/${part}"`)
})

it.each(readdirSync("assets/components/ui", { recursive: true, encoding: "utf8" }).filter(file => /\.(vue|ts)$/.test(file)))(
  "%s takes its height and its colours from the tokens",
  file => {
    // what the shadcn-vue CLI writes into a new part, and what a look then cannot change
    const own = readFileSync(`assets/components/ui/${file}`, "utf8").match(/(?<![\w-])(h-(7|8|9|10|11)|size-9|text-white)(?![\w-])/g)
    const allowed = file === "input/Input.vue" ? ["h-7"] : null
    expect(own, "write h-control, h-control-sm, h-control-lg, size-control or text-<role>-foreground (assets/css/tokens.css)").toEqual(allowed)
  },
)
