# Onefire

**One fire, every screen.** Your coding agent builds web apps where every screen is live, and there is no API to write.

You say what you want. The agent makes a real product: many people at once, rights, background
jobs, tests. Works with Claude Code, Codex and any agent that reads `SKILL.md` skills.

![Two browsers side by side. Mia, a waiter, adds an order; it appears on the screen of Leo, the cook. Leo marks it ready; Mia sees it.](docs/live.gif)

Two people, two browsers, recorded from the running app. The order is on the other screen in about 60 ms on one machine. Nobody
pressed refresh, and nobody wrote code to send it across. We stopped the server for half a minute and pressed Add:
when it came back, the order arrived by itself, on both screens.

## The idea: the app lives on the server

In a usual web app every browser holds its own copy of the data. Most of the work is keeping the
copies equal: endpoints, fetching, a cache, loading states, invalidation, a websocket on top.

Here there is one fire, and everybody sits around it. Think of a multiplayer game: the world is on the server, and each player's window shows a part of it. An app works the same way: **each open screen is a small process on the server that knows what
this person sees.** When something changes, the server sends each browser the difference, and the
browser draws it.

![The usual app: the browser holds a copy of the orders, their type, loading states and refetching, the server has routes, checks and socket events. Here: the server holds the order and the screen of each person, a browser only draws.](docs/idea.png)

| What you usually write | Here |
|---|---|
| REST or GraphQL endpoints, and a client for them | no endpoint: the screen names the actions a person may call |
| React Query, Redux, cache invalidation | nothing to invalidate: the server knows what changed |
| a websocket server, channels, subscriptions | `on: [Order]` |
| the type of an order on both sides | declared once, the TypeScript is generated |
| "may this person do it?" in every route | a rule of the order itself, for every way in |
| Redis, a queue, a cron service | the same process, and PostgreSQL |

If you know something close: it is like the live queries of Firebase or Convex, but on your own server
and PostgreSQL. It is like Phoenix LiveView or Livewire, but the screens are Vue and TypeScript.

## "Agents write the code now. Why care about the stack?"

Because what the stack does not do, the agent has to write. And read again before every change, and keep
in agreement, for as long as the app lives.

Take one wish: the cook sees a new order at once. In a usual app that is an endpoint, a check of rights, a
type, a cache, a socket event and a subscription. "Just add a websocket" is one of the six: a
socket is a pipe. Who gets the message, may they see it, what does the screen do with it, and what was missed
while the phone slept is still code. An agent writes all of it in a minute. Next week you add
a field to the order. Those places have to change together, and the one it missed looks fine until two people
are online.

Here the live part is `on: [Order]`, and a new field is a line in each of the three files below. When they
disagree, a check says so, with the line, before anybody opens the page.

**You used to choose a stack by how pleasant it is to type. Now you choose it by how much is left to get
wrong, and by who notices.**

**A mistake is caught by a machine, not by you.** One command, `mix precommit`, compiles, tests, and checks
types, rights, design and security. On a fresh project it takes about 30 seconds on an 8-core desktop. The errors are written for the
one who has to fix them:

```
error: act :several hides :usre_id, the action takes no such input
   --> lib/my_app_web/teams_live.ex:67:25
   = MyApp.Doc.share takes :table_id, :user_id
   = help: did you mean :user_id?
```

**Two of the tests you rarely meet.** One opens every screen as each kind of person, tries the ids of others, and
keeps who sees and does what as a table in git: access opened by accident is a changed line. The other presses
each button eight times at once, and finds what goes through twice.

**Even a small model gets there.** We gave the starter to a free one, DeepSeek V4.1 Flash, with a few
sentences about a workshop that lends its tools. In 35 minutes, with no help, it made a working app:
sign-in, rights, live updates, every check green.

**Then another agent tries to break it.** After every feature a fresh one, that did not write the code, goes at
it: as a stranger, eight times at once, with a screen left open.

## The code of that screen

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

**What the screen shows** and what a person may call from it. `on: [Order]` is all the realtime
there is.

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

**How it looks:** ordinary Vue. `act.mark_ready` is a typed function, generated from the order. This is the
list, without the imports and the form. The button is hidden from a waiter for comfort; what stops one is the policy above.

```vue
<script setup lang="ts">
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

You do not have to know Elixir to start. You will want to read it, and it reads like the above.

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

Without the last line it asks you questions first, one at a time. Then:

1. `/ash-bootstrap` makes the project: it runs, it is tested, and it builds into a release.
2. In a new session inside the project, `/next-slice` builds one feature: from the database to the screen,
   checked, looked at in a browser, committed. Repeat.

Have an app already? `/replatform-to-ash` reads its code, writes down what it does, and moves it feature by
feature. Every command, the checks and the files: [the guide](docs/guide.md).

## What is in the box

- **A project that is ready on day one:** about half a minute from the command to an app that runs and passes its checks.
- **Sign-in** by email and password, with one command, when the product needs it.
- **Parts for the screens** (shadcn-vue, Tailwind), and a way to give each product a look of its own, so that
  they do not all come out the same.
- **Eyes for the agent:** it opens the pages as any user, takes screenshots and reads the errors of the browser.
- **A release** in a Docker image, for Swarm, Kubernetes or a plain server.

Underneath: [Elixir](https://elixir-lang.org) and [Phoenix](https://phoenixframework.org) (a server made for
many live connections), [Ash](https://ash-hq.org) (data, actions and rights in one declaration),
[LiveVue](https://github.com/Valian/live_vue) and [`ash_live_vue`](https://github.com/Egorrko/ash_live_vue)
(the Vue screens on top).

## When not to take it

- **It must work offline.** A screen needs its server. A short break is survived, a day without a network is not.
- **The server is far from people.** A click goes to the server and back. A change can be shown at once and
  taken back on a refusal (`instant: true`), the rest feels the distance.
- **You need a native mobile app,** or a public API is the product. Ash can serve one; this starter does not set it up.
- **It is a site of articles.** A static generator is simpler.
- **Your team will not read Elixir.** The checks replace reading every line, not understanding the system
  when it breaks at night.

It is young: names and options still change. macOS is not supported yet.

## License

MIT
