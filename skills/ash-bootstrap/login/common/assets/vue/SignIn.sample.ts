import type SignIn from "./SignIn.vue"

type Props = InstanceType<typeof SignIn>["$props"]

const empty = { email: "", refused: false, changed: false, back: "/" }

export default {
  empty,
  refused: { ...empty, email: "anna@example.com", refused: true },
  changed: { ...empty, changed: true },
} satisfies Record<string, Props>
