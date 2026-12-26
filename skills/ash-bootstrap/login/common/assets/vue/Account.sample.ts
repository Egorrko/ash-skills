import type Account from "./Account.vue"

type Props = InstanceType<typeof Account>["$props"]

export default {
  filled: { user: { id: "1", email: "anna@example.com" } },
  long: { user: { id: "1", email: "anna-maria.konstantinopolskaya@department-of-shipping.example.com" } },
} satisfies Record<string, Props>
