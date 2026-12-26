# Onefire

**One fire, every screen.** A stack for business apps that a coding agent writes: roles, statuses, approvals, many people working on
the same data.

The agent writes each rule once, on the data. Permissions, types and live screens follow from it, and a machine catches the mistakes agents
usually make. Works with Claude Code, Codex and any agent that reads `SKILL.md` skills.

![Two browsers side by side. Mia, a waiter, adds an order; it appears on the screen of Leo, the cook. Leo marks it ready; Mia sees it.](docs/live.gif)

Nobody pressed refresh, and nobody wrote code to send the order across. That part comes for free.

## Week four

Any stack looks good on day one. So we gave this app the kind of request you get in week four:

> We are opening a second restaurant. Waiters and cooks see only the orders of their own place. A manager sees both. A waiter can cancel an
> order, but only while it is still cooking, even if the cook presses Ready at the same moment. And I want to see who did what, and when.

![Four windows of the app after the change. Mia, a waiter at Harbour, adds an order; Leo, the cook there, and Nina, the manager of both restaurants, see it; Zoe, a waiter at Station, does not. Then Mia presses Cancel and Leo presses Ready at the same moment: only Ready goes through, and Mia sees why.](docs/week-four.gif)

Claude Opus 5.6 built it in 10 minutes, tests included: **158 lines of product code in 8 files, and none of them is about live updates.**
[The whole diff](docs/week-four.md) is here to compare with your own stack. Who sees which order is one rule:

```elixir
policy action_type([:read, :update]) do
  authorize_if expr(place_id == ^actor(:place_id))
  authorize_if actor_attribute_equals(:role, :manager)
end
```

## "Agents write the code now. Why care about the stack?"

Whatever the stack does not do, the agent has to write, and keep consistent for as long as the app lives. And if you don't read that code,
who notices a mistake?

**A hole in the permissions.** We let the rule above slip to "anyone signed in". It compiled, and every screen opened. The test did not pass:

![Two tables of who can see an order. Before: a waiter and a cook see the order of their own restaurant, the manager sees both. After the change three cells are red: the waiter, the cook and the other waiter see orders of a restaurant that is not theirs.](docs/rights.png)

**Two people at once.** A test calls an action eight times in a row, then eight times at once. When we moved the "still cooking" check out of the
database, it answered: `one after another: 1 of 8 carried out`, `at once: 8 of 8`.

**A wrong name.** It stops the compiler, with the line and the fix: `help: did you mean :user_id?`

All of this is one command, `mix precommit`: about 30 seconds on a fresh project.

## How it works

Think of a multiplayer game: the world is on the server, and each player's window shows a part of it. Here **each open screen is a small
process on the server that knows what this person sees.** Something changes, and the server sends each browser the difference.

![The usual app: the browser holds a copy of the orders, their type, loading states and refetching, the server has routes, checks and socket events. Here: the server holds the order and the screen of each person, a browser only draws.](docs/idea.png)

So there are no endpoints, no client cache and no websocket code to write. A screen says what it shows and what a person may do:

```elixir
data :orders, &orders/1, on: [Order]
act :add_order, Order, :create, once: true
act :mark_ready, Order, :mark_ready, once: true
```

<details>
<summary><b>All the code of the first screen</b>: the order, the screen, the Vue component</summary>

**What an order is,** and who may do what with it. The database migration is generated from it.

```elixir
defmodule Kitchen.Orders.Order do
  use Ash.Resource,
    domain: Kitchen.Orders,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    notifiers: [AshLiveVue.Notifier]

  postgres do
    table "orders"
    repo Kitchen.Repo
  end

  actions do
    defaults [:read, create: [:table, :dish]]

    update :mark_ready do
      change set_attribute(:status, :ready)
    end
  end

  policies do
    policy action(:read) do
      authorize_if actor_present()
    end

    policy action(:create) do
      authorize_if actor_attribute_equals(:role, :waiter)
    end

    policy action(:mark_ready) do
      authorize_if actor_attribute_equals(:role, :cook)
    end
  end

  attributes do
    uuid_primary_key :id
    attribute :table, :integer, allow_nil?: false, public?: true, constraints: [min: 1]
    attribute :dish, :string, allow_nil?: false, public?: true, constraints: [max_length: 60]
    attribute :status, :atom, default: :cooking, constraints: [one_of: [:cooking, :ready]]
    create_timestamp :added_at
  end
end
```

`status` has no `public?: true` on purpose: nobody sets it from outside, only `mark_ready` changes it.

**What the screen shows,** and what a person may call from it. `on: [Order]` is all the realtime there is.

```elixir
defmodule KitchenWeb.OrdersLive do
  use KitchenWeb, :live_view
  use AshLiveVue

  alias Kitchen.Orders
  alias Kitchen.Orders.Order

  data :orders, &orders/1, on: [Order]
  act :add_order, Order, :create, once: true
  act :mark_ready, Order, :mark_ready, once: true

  @impl true
  def mount(_params, _session, socket), do: {:ok, AshLiveVue.load(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.vue role={@current_user.role} orders={@orders} v-component="Orders" />
    </Layouts.app>
    """
  end

  defp orders(%{current_user: user}) do
    with {:ok, orders} <- Orders.list_orders(actor: user, query: [sort: [added_at: :desc]]),
         do: {:ok, Enum.map(orders, &Map.take(&1, [:id, :table, :dish, :status]))}
  end
end
```

**How it looks:** ordinary Vue, shortened here: no form, layout, error text or other imports. `ordersLive` is generated by `mix compile`
from the screen above, so `act.mark_ready` is a typed function. The button is hidden from a waiter for convenience; what
stops them is the policy.

```vue
<script setup lang="ts">
import { ordersLive } from "@/lib/screens/orders-live"

type Order = { id: string; table: number; dish: string; status: "cooking" | "ready" }
const props = defineProps<{ role: "waiter" | "cook"; orders: Order[] }>()
const { data, act, error } = useScreen(ordersLive, props)
</script>

<template>
  <Item v-for="order in data.orders" :key="order.id">
    <ItemContent>Table {{ order.table }}: {{ order.dish }}</ItemContent>
    <Badge v-if="order.status === 'ready'">Ready</Badge>
    <Button v-else-if="role === 'cook'" @click="act.mark_ready({ id: order.id })">Ready</Button>
    <Badge v-else>Cooking</Badge>
  </Item>
</template>
```

</details>

## You don't know Elixir?

You have just read some. The agent writes it, and the interface is ordinary Vue and TypeScript.

- **Models know Python better, but need that less here.** The project carries instructions for its exact library versions, there is one way to build a
  screen, and the checks say what to fix. A free model, DeepSeek V4.1 Flash, made a working app with sign-in in 35 minutes with no help. One run,
  not a benchmark.
- **One failure stays one failure.** We killed one open screen of 2,000; the other 1,999 did not notice.
- **Heavy work does not freeze the rest.** An order took 8 ms on an idle server and 9 ms with every core busy.
- **An agent can ask the running app** what is open, what is stuck and what a person has on their screen, without adding logs and deploying again.

<details>
<summary><b>Questions a reviewer asks</b>: load, lost connections, reports, sign-in, updates</summary>

**Does `on: [Order]` query the database for every open screen?** Yes, under each person's own rights, but in turn: changes within 50 ms are read
together, and by default these reads take at most half of the database pool. With 1,000 screens open on a list of 200 orders, a new order reached
half of them in 0.6 s and the last one in 1.3 s. `on: [{Order, place_id: ...}]` leaves the screens of other places asleep.

**The connection drops after a click?** With `once: true` the tab keeps the click, through a reload too, and repeats it. Its id is saved in the same
transaction as the change, so nothing happens twice. The rules are checked when it arrives; after a minute it is refused, not carried out late.

**Can I add the same tests to FastAPI or Express?** For the routes you remember. There a route, a socket event and a job are separate code, and nothing lists
what each one returns and to whom. Here a screen declares both, so a test can walk through all of them, and in a project with sign-in a forgotten
screen turns the tests red. It is not a sandbox: a handwritten controller is outside that table, and an agent that sets out to get around the checks can.

**Isn't that row-level security?** PostgreSQL can keep the rule in one place too. Here it also decides who may call an action, and says why not.

**Reports, files, jobs, sign-in?** Slow reports run in the background of a screen, uploads show progress, jobs are retried (Oban). Email and password sign-in is one
command; Google and other OAuth is supported by Ash Authentication and set up by hand. Nothing is ready for Excel or PDF export.

**How do I look inside production?** `bin/my_app rpc 'IO.inspect(Phoenix.LiveView.Debug.list_liveviews())'` lists every open screen. It is a full shell, not a
read-only one, so decide who gets it. In development: `bin/app eval`, `sql`, `logs`.

**What if Onefire changes?** Your project is an ordinary Phoenix app with its own copy of everything. It does not need this repo to run, and improvements to the
starter do not arrive by themselves.

Measured on a production build, Ryzen 7 5800X. An open screen took about 0.35 MB, connection included.

</details>

## Start

On Linux, paste this to your agent:

```text
Install Onefire: follow https://github.com/Egorrko/onefire/blob/main/INSTALL.md
```

It takes about five minutes, once. Then open a new session in an empty directory and say what you want:

```text
/new-ash-project kitchen
Orders for a small restaurant: waiters add them, the kitchen marks them ready.
Decide everything else yourself.
```

`/ash-bootstrap` then makes the project, and `/next-slice` builds one feature at a time: from the database to the screen, tested and looked at in a
browser. Have an app already? `/replatform-to-ash` reads it and plans the move. [The guide](docs/guide.md) has the rest: every command, the checks, deployment.

## When not to take it

- **It must work offline,** or the server is far from the people: every click goes there and back.
- **You need a native mobile app or a public API.** Ash can serve one, this starter does not set it up.
- **It is a site of articles.** A static generator is simpler.
- **Your team reviews every line by hand,** and nobody wants to learn Elixir. Somebody still has to understand the system when it breaks.

It is young: names still change, and the screen library has one author. No macOS yet.

Built on [Elixir](https://elixir-lang.org), [Phoenix](https://phoenixframework.org), [Ash](https://ash-hq.org),
[LiveVue](https://github.com/Valian/live_vue) and [`ash_live_vue`](https://github.com/Egorrko/ash_live_vue). MIT.
