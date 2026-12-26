import type SignIn from "./SignIn.vue"

type Props = InstanceType<typeof SignIn>["$props"]

const empty = { email: "", refused: null, changed: false, back: "/" }

export default {
  empty,
  refused: { ...empty, email: "anna@example.com", refused: "password" },
  tooMany: { ...empty, email: "anna@example.com", refused: "too_many" },
  changed: { ...empty, changed: true },
} satisfies Record<string, Props>
