// A look gives every value of the kit, a text in it is read on its ground in both themes (WCAG AA,
// 4.5 to 1), and a product stands on a look of its own (docs/ui.md, "The look").
import { existsSync, readFileSync, readdirSync } from "node:fs"
import Color from "colorjs.io"
import { describe, expect, it } from "vitest"

const read = (file: string) => readFileSync(`assets/css/${file}`, "utf8")
const looks = readdirSync("assets/css/looks").map(file => file.replace(".css", ""))

/** The looks the starter came with, by their --primary: a copy under another name is still a sample. */
const SAMPLES: Record<string, string> = { workbench: "oklch(0.42 0.075 215)", playground: "oklch(0.46 0.2 308)" }

/** What a look decides beside the colours. A name left out would fall to nothing in silence. */
const SHAPE = [
  "font-sans", "heading-font", "heading-weight", "heading-tracking", "heading-case",
  "spacing", "control", "radius", "control-radius", "badge-radius",
  "line", "row-line", "control-line", "badge-line", "badge-fill",
  "shade-low", "shade-high", "shade-control",
]

/** Text, and the grounds it is put on. */
const PAIRS: Record<string, string[]> = {
  foreground: ["background", "card", "popover", "muted", "field"],
  "muted-foreground": ["background", "card", "popover", "muted", "field"],
  "card-foreground": ["card"],
  "popover-foreground": ["popover"],
  "primary-foreground": ["primary"],
  "secondary-foreground": ["secondary"],
  "accent-foreground": ["accent"],
  primary: ["background", "card"],
  ...Object.fromEntries(["destructive", "success", "warning"].flatMap(state => [
    [state, ["background", "card", "popover"]],
    [`${state}-foreground`, [state]],
  ])),
}

function tokens(look: string, theme: string) {
  const css = read(`looks/${look}.css`)
  const block = (selector: string) => css.split(`${selector} {`)[1]?.split("}")[0] ?? ""
  const values = block(`[data-look=${look}]`) + (theme === "dark" ? block(`[data-look=${look}][data-theme=dark]`) : "")
  return Object.fromEntries([...values.matchAll(/--([\w-]+): ([^;]+);/g)].map(([, name, value]) => [name, value]))
}

const config = readFileSync("config/config.exs", "utf8")
const chosen = /^config :\w+, look: "([\w-]+)"/m.exec(config)?.[1] ?? ""
const isSample = (look: string) => look in SAMPLES || Object.values(SAMPLES).includes(tokens(look, "light").primary ?? "")

// a fresh project has neither the analysis nor a screen but the demo and those of bin/add-login
const GIVEN = ["VueDemo.vue", "SignIn.vue", "Register.vue", "Account.vue"]
const screens = readdirSync("assets/vue", { recursive: true, encoding: "utf8" }).filter(file => file.endsWith(".vue") && !file.startsWith("dev/") && !GIVEN.includes(file))
const isProduct = existsSync("docs/product") || screens.length > 0

describe.runIf(isProduct)("the look of the product", () => {
  it("is its own, not a sample of the starter", () => {
    if (isSample(chosen)) throw new Error(`The product stands on "${chosen}", a sample every new project comes with, so it looks like all of them.
Give it a look of its own, docs/ui.md, "The look": the idea in docs/product/ui.md, three looks made from it,
the owner compares them on /dev/ui?compare and names one, and it goes to config/config.exs:

  config :<app>, look: "<name>"`)
  })

  it("is the only one left", () => {
    const extra = isSample(chosen) ? [] : looks.filter(look => look !== chosen)
    expect(extra, `the look is chosen, "${chosen}": delete the other files of assets/css/looks, their @import in app.css, and the fonts only they used`).toEqual([])
  })
})

it("the look of config.exs has its file", () => {
  expect(looks, "config/config.exs, look:").toContain(chosen)
})

it("every font is used by a look", () => {
  const used = looks.map(look => read(`looks/${look}.css`)).join("")
  const sheets = readdirSync("assets/css/fonts").filter(file => used.includes(`@import "../fonts/${file}";`))
  expect(readdirSync("assets/css/fonts").filter(file => !sheets.includes(file)), "no look imports it: delete it in assets/css/fonts, its files and its licence in assets/fonts").toEqual([])
  const faces = sheets.map(file => read(`fonts/${file}`)).join("")
  expect(readdirSync("assets/fonts").filter(file => file.endsWith(".woff2") && !faces.includes(file)), "no file of assets/css/fonts names it: delete it, and the licence if it was the last").toEqual([])
})

it.each(looks)("the look %s gives every value", look => {
  const values = tokens(look, "light")
  expect(SHAPE.filter(name => !(name in values)), `write them in css/looks/${look}.css; what each does: docs/ui.md, "The look"`).toEqual([])
})

it.each(looks)("the look %s is imported in app.css", look => {
  expect(read("app.css")).toContain(`@import "./looks/${look}.css";`)
})

describe.each(looks.flatMap(look => [[look, "light"], [look, "dark"]] as const))("%s, %s", (look, theme) => {
  const values = tokens(look, theme)
  /** The value of a token, through var(--another) if it is one. */
  const color = (name: string): Color => {
    expect(values[name], `--${name} has no value in css/looks/${look}.css`).toBeDefined()
    const other = /^var\(--([\w-]+)\)$/.exec(values[name]!)?.[1]
    return other ? color(other) : new Color(values[name]!).to("srgb").toGamut({ method: "clip" })
  }

  it.each(Object.entries(PAIRS).flatMap(([text, grounds]) => grounds.map(ground => [text, ground] as const)))("%s on %s", (text, ground) => {
    const contrast = color(text).contrast(color(ground), "WCAG21")
    expect(contrast, `--${text} on --${ground} in css/looks/${look}.css: move their lightness apart`).toBeGreaterThanOrEqual(4.5)
  })

  // what badge-tone of css/tokens.css draws, on the grounds a badge is put on
  it.each(["primary", "secondary", "destructive", "success", "warning"])("a badge of %s", tone => {
    const fill = Number.parseFloat(values["badge-fill"] ?? "") / 100
    const bare = color(tone === "secondary" ? "secondary-foreground" : tone)
    const text = bare.mix(color(`${tone}-foreground`), Math.min(1, Math.max(0, fill * 2 - 1)), { space: "oklab" }).to("srgb")
    for (const ground of ["background", "card", "muted"]) {
      const drawn = color(ground).mix(color(tone), fill, { space: "srgb" })
      expect(text.contrast(drawn, "WCAG21"), `a badge of --${tone} on --${ground} in css/looks/${look}.css, --badge-fill ${values["badge-fill"]}: a fill is 100%, a tint about 12%, or move --${tone} away from the ground`).toBeGreaterThanOrEqual(4.5)
    }
  })
})
