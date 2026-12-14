// A component test: VueDemo mounted in jsdom with the props the LiveView sends and a
// stand-in for the LiveView hook. A copy of this file is the pattern for a new screen.
import { mount } from "@vue/test-utils"
import { describe, expect, it, vi } from "vitest"
import VueDemo from "./VueDemo.vue"

const todos = [
  { id: 1, text: "Learn LiveVue basics", completed: true },
  { id: 2, text: "Build an interactive component", completed: false },
]
const form = { name: "todo", values: { text: "" }, errors: {}, valid: true }

// The todo rows: the list items with a checkbox (the features note is a list too)
const rows = (wrapper: ReturnType<typeof mount>) =>
  wrapper.findAll("li").filter(li => li.find('input[type="checkbox"]').exists())

function mountDemo() {
  const live = {
    pushEvent: vi.fn(),
    handleEvent: vi.fn(() => () => {}),
    removeHandleEvent: vi.fn(),
  }
  // "_live_vue" is LiveVue's inject key for the hook (live_vue/assets/use.ts)
  const wrapper = mount(VueDemo, { props: { todos, form }, global: { provide: { _live_vue: live } } })
  return { wrapper, live }
}

describe("VueDemo", () => {
  it("renders the todos from props", () => {
    const { wrapper } = mountDemo()
    expect(rows(wrapper).map(li => li.text())).toEqual([
      expect.stringContaining("Learn LiveVue basics"),
      expect.stringContaining("Build an interactive component"),
    ])
  })

  it("filters on the client without a server round trip", async () => {
    const { wrapper, live } = mountDemo()
    const active = wrapper.findAll("button").find(b => b.text().startsWith("Active"))
    await active!.trigger("click")
    expect(rows(wrapper)).toHaveLength(1)
    expect(live.pushEvent.mock.calls).toEqual([])
  })

  it("sends toggle_todo with the todo's id", async () => {
    const { wrapper, live } = mountDemo()
    await wrapper.find('input[type="checkbox"]').trigger("change")
    expect(live.pushEvent).toHaveBeenCalledWith("toggle_todo", { id: 1 })
  })
})
