// A text is read on its ground in every look and theme: WCAG AA, 4.5 to 1.
import { readFileSync, readdirSync } from "node:fs"
import Color from "colorjs.io"
import { describe, expect, it } from "vitest"

const read = (file: string) => readFileSync(`assets/css/${file}`, "utf8")
const looks = readdirSync("assets/css/looks").map(file => file.replace(".css", ""))

/** Text, and the grounds it is put on. */
const PAIRS: Record<string, string[]> = {
  foreground: ["background", "card", "popover", "muted"],
  "muted-foreground": ["background", "card", "popover", "muted"],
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

it.each(looks)("the look %s is imported in app.css", look => {
  expect(read("app.css")).toContain(`@import "./looks/${look}.css";`)
})

describe.each(looks.flatMap(look => [[look, "light"], [look, "dark"]] as const))("%s, %s", (look, theme) => {
  const values = tokens(look, theme)
  it.each(Object.entries(PAIRS).flatMap(([text, grounds]) => grounds.map(ground => [text, ground] as const)))("%s on %s", (text, ground) => {
    const shown = (name: string) => {
      expect(values[name], `--${name} has no value in css/looks/${look}.css`).toBeDefined()
      return new Color(values[name]!).to("srgb").toGamut({ method: "clip" })
    }
    const contrast = shown(text).contrast(shown(ground), "WCAG21")
    expect(contrast, `--${text} on --${ground} in css/looks/${look}.css: move their lightness apart`).toBeGreaterThanOrEqual(4.5)
  })
})
