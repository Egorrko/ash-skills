// What stands in for the server when a screen is drawn on its sample: the page /dev/ui and samples.test.ts.
import type { Component } from "vue"

export type Sample = Record<string, Record<string, unknown>>

/** The LiveView of a screen that has none: an act is refused in words, an event goes nowhere. */
export const sampleLive = {
  // "who": a screen asks it before the acts that it keeps over a lost connection
  pushEvent: (_event: string, payload: { who?: true }) =>
    Promise.resolve(payload.who ? { who: "sample" } : { ok: false, code: "sample", error: "A sample: nothing is saved." }),
  handleEvent: () => () => {},
  removeHandleEvent: () => {},
}

const samples = import.meta.glob<Sample>("../**/*.sample.ts", { eager: true, import: "default" })
const components = import.meta.glob<Component>(["../**/*.vue", "!./**"], { eager: true, import: "default" })

/** The screens that have a sample, by the path of the component. */
export const screens = Object.entries(samples).flatMap(([path, states]) => {
  const file = path.replace(/\.sample\.ts$/, ".vue")
  const component = components[file]
  return component ? [{ file, name: file.slice(3, -4), component, states }] : []
})
