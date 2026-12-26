// A component test: VueDemo mounted in jsdom with the props the LiveView sends and a
// stand-in for the LiveView hook. A copy of this file is the pattern for a new screen.
import { flushPromises, mount } from "@vue/test-utils"
import { describe, expect, it, vi } from "vitest"
import VueDemo from "./VueDemo.vue"

const todos = [
  { id: "1", text: "Learn LiveVue basics", completed: true },
  { id: "2", text: "Build an interactive component", completed: false },
]

const rows = (wrapper: ReturnType<typeof mount>) => wrapper.findAll('[role="listitem"]')

function mountDemo() {
  const live = {
    // never answered: what the page shows meanwhile is its own
    pushEvent: vi.fn((): Promise<unknown> => new Promise(() => {})),
    handleEvent: vi.fn(() => () => {}),
    removeHandleEvent: vi.fn(),
  }
  // "_live_vue" is LiveVue's inject key for the hook (live_vue/assets/use.ts)
  const wrapper = mount(VueDemo, { props: { todos }, global: { provide: { _live_vue: live } } })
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

  it("completes a todo at once and calls the act with its id", async () => {
    const { wrapper, live } = mountDemo()
    await wrapper.find('[role="checkbox"]').trigger("click")
    expect(live.pushEvent).toHaveBeenCalledWith(
      "ash",
      expect.objectContaining({ act: "complete_todo", input: { id: "1", completed: false } }),
    )
    // before the answer: `instant`
    expect(wrapper.find('[role="checkbox"]').attributes("aria-checked")).toBe("false")
  })

  it("does not send a todo that the action would refuse", async () => {
    const { wrapper } = mountDemo()
    await wrapper.find("#todo-text").setValue("x".repeat(51))
    expect(wrapper.find('button[type="submit"]').attributes("disabled")).toBeDefined()
  })

  it("shows at the field what the server refused in it", async () => {
    const { wrapper, live } = mountDemo()
    live.pushEvent.mockResolvedValue({ ok: false, code: "invalid", error: "has already been taken", field: "text" })
    await wrapper.find("#todo-text").setValue("Milk")
    await wrapper.find("form").trigger("submit")
    await flushPromises()
    expect(wrapper.find("form [role=alert]").text()).toBe("has already been taken")
    expect(wrapper.find("#todo-text").attributes("aria-invalid")).toBe("true")
  })
})
