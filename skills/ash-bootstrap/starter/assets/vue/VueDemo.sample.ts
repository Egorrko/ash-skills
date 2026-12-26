import type VueDemo from "./VueDemo.vue"

type Props = InstanceType<typeof VueDemo>["$props"]

export default {
  filled: {
    todos: [
      { id: "1", text: "Read what the screen is given", completed: true },
      { id: "2", text: "Write the longest todo that fits, fifty characters", completed: false },
    ],
  },
  empty: { todos: [] },
} satisfies Record<string, Props>
