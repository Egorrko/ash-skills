import type Register from "./Register.vue"

type Props = InstanceType<typeof Register>["$props"]

const typed = { email: "anna@example.com", back: "/" }

export default {
  empty: { email: "", refused: null, back: "/" },
  taken: { ...typed, refused: "email" },
  short: { ...typed, refused: "password" },
  differs: { ...typed, refused: "password_confirmation" },
  failed: { ...typed, refused: "form" },
} satisfies Record<string, Props>
