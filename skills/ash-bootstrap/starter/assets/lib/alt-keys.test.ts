import { flushPromises, mount } from "@vue/test-utils"
import { afterEach, beforeEach, expect, it } from "vitest"
import { h } from "vue"
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu"
import { Select, SelectContent, SelectItem, SelectTrigger } from "@/components/ui/select"

// a screen that listens at the window for Alt with a key, and only to what nobody has taken
const heard: string[] = []
const listen = (event: KeyboardEvent) => {
  if (!event.altKey || event.defaultPrevented) return
  heard.push(event.key)
  event.preventDefault()
}
beforeEach(() => window.addEventListener("keydown", listen))
afterEach(() => {
  window.removeEventListener("keydown", listen)
  heard.length = 0
  document.body.innerHTML = ""
})

const menu = () => mount(() => h(DropdownMenu, null, () => [
  h(DropdownMenuTrigger, null, () => "More"),
  h(DropdownMenuContent, null, () => h(DropdownMenuItem, null, () => "One")),
]), { attachTo: document.body })
const select = () => mount(() => h(Select, null, () => [
  h(SelectTrigger, null, () => "Kind"),
  h(SelectContent, null, () => h(SelectItem, { value: "one" }, () => "One")),
]), { attachTo: document.body })

async function press(key: string, altKey: boolean) {
  const button = document.querySelector("button")!
  const event = new KeyboardEvent("keydown", { key, code: key, altKey, bubbles: true, cancelable: true })
  button.dispatchEvent(event)
  await flushPromises()
  return { taken: event.defaultPrevented, opened: button.getAttribute("aria-expanded") === "true" }
}

it.each([["a menu", menu], ["a list", select]])("Alt with a key on the button of %s goes to the screen, once", async (_, part) => {
  const wrapper = part()
  const keys = ["ArrowDown", "ArrowUp", "ArrowLeft", "ArrowRight", "Enter"]
  for (const key of keys) expect(await press(key, true)).toEqual({ taken: true, opened: false })
  expect(heard).toEqual(keys)
  wrapper.unmount()
})

it.each([["a menu", menu, "ArrowDown"], ["a menu", menu, "Enter"], ["a list", select, "ArrowDown"], ["a list", select, "Enter"]])("%s still opens by the key alone (%#)", async (_, part, key) => {
  const wrapper = part()
  expect(await press(key, false)).toEqual({ taken: true, opened: true })
  expect(heard).toEqual([])
  wrapper.unmount()
})
