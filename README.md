# Onefire

**One fire, every screen.** A stack for business apps that a coding agent writes: roles, statuses, approvals, background
jobs, many people working on the same data.

You say what you want. The agent writes the rules once, on the data. Permissions, types, live screens and most of the
checks follow from them, so there is little code, and a machine finds the mistakes agents usually make. Works
with Claude Code, Codex and any agent that reads `SKILL.md` skills.

![Two browsers side by side. Mia, a waiter, adds an order; it appears on the screen of Leo, the cook. Leo marks it ready; Mia sees it.](docs/live.gif)

Two people, two browsers, recorded from the running app. The order reaches the other screen in about 60 ms on one machine.
Nobody pressed refresh, and nobody wrote code to send it across: that part comes for free.

[Start](#start) · [The code](#the-code-of-that-screen) · [You don't know Elixir?](#you-dont-know-elixir-does-it-matter) · [When not to take it](#when-not-to-take-it)

## Week four

Any stack looks good on day one. So we took the small app above and gave it the kind of request you get in week four:

> We are opening a second restaurant. Waiters and cooks see only the orders of their own place. A manager sees both and
> changes nothing. A waiter can cancel an order, but only while it is still cooking, even if the cook presses Ready at the
> same moment. And I want to see who did what on each order, and when.

![Four windows of the app after the change. Mia, a waiter at Harbour, adds an order; Leo, the cook there, and Nina, the manager of both restaurants, see it; Zoe, a waiter at Station, does not. Then Mia presses Cancel and Leo presses Ready at the same moment: only Ready goes through, and Mia sees why.](docs/week-four.gif)

These are screens of the running app; only the pauses are edited. Claude Opus 5.6 built it in 16 minutes. The commit, counted by `git`:

| | Files | Lines added |
|---|---|---|
| Product code | 8 | 158 |
| of it, code to keep open screens up to date | 0 | 0 |
| Tests | 6 | 192 |
| Generated: migration (13 lines of it by hand), snapshots, types | 7 | 550 |

The parts that usually go wrong are the shortest. Who sees which order is one rule on the order, and it covers the list, every
press of a button, and any job that runs on behalf of a person:

```elixir
policy action_type([:read, :update]) do
  authorize_if expr(place_id == ^actor(:place_id))
  authorize_if actor_attribute_equals(:role, :manager)
end
```

"Ready" and "Cancel" pressed at the same moment is one line in each action. It becomes a condition of the SQL
`UPDATE`, so exactly one of them wins:

```elixir
change filter(expr(status == :cooking))
```

In a typical API and SPA codebase the same request touches the filter of every query that returns orders, the check in every
route that changes one, the choice of who gets each socket event, the payload of that event, the client's types and its
cache. Each is easy to write. The one that was missed looks fine until the wrong person opens the page. We did not build that
version, so there is no number for it here; [the whole diff of ours](docs/week-four.md) is in the repo, to compare with your own stack.

## "Agents write the code now. Why care about the stack?"

Whatever the stack does not do, the agent has to write, re-read before every change, and keep consistent for as long as the app
lives.

And fewer and fewer people read that code. "Take Python, you can read it" is a good argument if you do read
it. If you don't, the choice is between two kinds of unread code:

- the agent wrote the code, wrote the tests for it, and says everything is green;
- the agent wrote the code, and types, permissions, races and the contract between server and browser are checked by tools it did not write.

**You used to choose a stack by how pleasant it is to type. Now you choose it by how much is left to get wrong, and who
notices when it does.**

**One command checks everything.** `mix precommit` compiles, tests, and checks types, permissions, design and security. It takes
about 30 seconds on a fresh project on an 8-core desktop, and 81 seconds on the restaurant after week four, on a busy one. The errors
are written for whoever has to fix them (shortened):

```
error: act :several hides :usre_id, the action takes no such input
   --> lib/my_app_web/teams_live.ex:67:25
   = MyApp.Doc.share takes :table_id, :user_id
   = help: did you mean :user_id?
```

**Who can see and do what is a table in git.** The agent adds each screen to a test that
opens it as each kind of person, tries other people's ids, and writes down the result. We loosened the rule from week four the way a hurried agent might, to "anyone signed in can
read orders". It compiles and it runs. The test did not pass:

![Two tables of who can see an order. Before: a waiter and a cook see the order of their own restaurant, the manager sees both. After the change three cells are red: the waiter, the cook and the other waiter see orders of a restaurant that is not theirs.](docs/rights.png)

In the terminal it looks like this (the list of fields is cut):

```diff
  waiter   cook     other_waiter  manager  nobody
- sees     sees     -             sees     no page  orders, ramen
- -        -        sees          sees     no page  orders, other_tart
+ sees     sees     sees          sees     no page  orders, ramen
+ sees     sees     sees          sees     no page  orders, other_tart
```

You can review that without knowing any Elixir: a waiter now sees the other restaurant's orders.

**Actions are called eight times at once.** Another test compares that with eight calls in a row. It is for whatever may happen only once: an
approval, a payment, the last item in stock. When we moved
the "still cooking" check from the database into code, it reported (shortened):

```
act :cancel (Order.cancel)
  one after another: 1 of 8 carried out, then "is no longer cooking"
  at once:           8 of 8 carried out
```

**Can you add the same tests to FastAPI or Express?** You can write them for the routes you remember. The hard part is the
list: a route, a socket event and a background job are separate pieces of code, and nothing says which records each
one returns or whom it should refuse. Here a screen declares its data and its
actions, so a test can walk through all of them, and in a project with sign-in a screen that is in no table turns the tests red. A handwritten
controller is still possible. The table does not cover it, but the rules on the data do, and a direct `Repo` call or an `authorize?: false` fails a
check unless the file is listed with a reason. It is not a sandbox: an agent that sets out to get around the checks can.

## How it works

In a typical web app every browser holds its own copy of the data, and much of the work is keeping the copies equal.
Here there is one fire, and everybody sits around it. Think of a multiplayer game: the world is on the server, and each player's
window shows a part of it. **Each open screen is a small process on the server that knows what this person sees.** When
something changes, the server sends each browser the difference, and the browser draws it.

![The usual app: the browser holds a copy of the orders, their type, loading states and refetching, the server has routes, checks and socket events. Here: the server holds the order and the screen of each person, a browser only draws.](docs/idea.png)

| What you usually write | Here |
|---|---|
| "may this person do it?" in every route | a rule on the order itself, for every way in |
| REST or GraphQL endpoints, and a client for them | no endpoint: the screen names the actions a person may call |
| types and checks of every request, on both sides | generated from the action; the shape of what a screen shows is checked against its Vue component |
| React Query, Redux, cache invalidation | no cache in the browser: a change made by an action is announced to the open screens |
| a websocket server, channels, subscriptions | `on: [Order]` |
| Redis, a queue, a cron service | the same server program, and PostgreSQL |

If you know something close: the live part is like Firebase or Convex, but on your own server and PostgreSQL. Underneath it is Phoenix LiveView, much
like Livewire, but the screens are Vue and TypeScript.

## The code of that screen

This is the app from the GIF, before week four.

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

## You don't know Elixir. Does it matter?

Less than it seems. You have just read most of what there is to read: short declarations of who may do what. An agent writes
them, and the interface is ordinary Vue and TypeScript.

**"But models know Python better."** They do. Here they have to rely on that knowledge less:

- the project carries its own instructions for Ash, Phoenix and Vue screens, built from the exact library versions it uses, and a
  hook reminds Claude Code which one to load before an edit;
- there is one way to build a screen, not ten;
- a wrong name or input stops the compiler, with the line and the fix, as in the example above.

We gave the starter to a free model, DeepSeek V4.1 Flash, with a few sentences about a workshop that lends its tools. In 35
minutes, with no help, it made a working app: sign-in, permissions, live updates, every check green. The rules for tools and loans
came to 221 lines, and the server side of the screen to 80. That was one run, not a benchmark.

**What Elixir gives you.** It runs on the Erlang VM, which was built for telephone exchanges: many connections and no downtime. We
measured a production build of the app above on a desktop with a Ryzen 7 5800X:

- **One failure stays one failure.** Every screen, request and job is a separate process with its own memory. With 2,000 screens open
  we killed one; the other 1,999 did not notice. In a real crash the browser reconnects and gets a new screen.
- **Heavy work does not freeze the rest.** The VM preempts a busy process on its own, so there is no event
  loop to block. Adding an order took 8 ms on an idle server, and 9 ms with 32 busy loops running on its 16 threads.
- **One server process uses every core.** Screens, background jobs and scheduled tasks live in it together. Each open screen took about 0.35 MB, connection
  included.
- **You can ask the running app.** `bin/my_app rpc` runs a line of code inside production. This one lists every open screen, and
  `Phoenix.LiveView.Debug.socket(pid)` shows what a person has on theirs:

  ```
  bin/my_app rpc 'IO.inspect(Phoenix.LiveView.Debug.list_liveviews())'
  ```

  An agent can find out why something is stuck without adding logs and deploying again. It is a full shell, not a read-only one, so
  decide who gets it. In development `bin/app eval`, `sql` and `logs` do the same.

Most people only meet these ideas in a textbook. Here you use them in your own product.

## Questions a reviewer asks

**Does `on: [Order]` run a query for every screen on every click?** Every screen showing orders reads them again, under its own
person's rights, but not all at once. Changes within 50 ms are read together, on each server these re-reads take at most half of the
database pool by default, and the slower a query is, the longer the pause before the next one. With 1,000 screens open on a list of 200 orders, one new
order reached half of them in 0.6 s and the last one in 1.3 s, with 5 reads at a time. Where a screen shows one
place, `on: [{Order, place_id: ...}]` leaves the screens of the others asleep. Only the difference goes to the browser.

**What happens to a click when the connection drops?** With `once: true` the tab keeps it, through a reload too, and
repeats it until the server answers. Each click has an id, saved in the same transaction as the change, so a repeat gets the
first answer instead of a second order. We stopped the server for half a minute and pressed Add: when it came back, the order
arrived on both screens. The rules are checked when the click arrives. If it is refused, the person sees why, and
what they typed stays in the form. A click that has not reached the server within a minute is refused, not carried out late.

**What if Ash is too slow for one query?** Write SQL for that one; the screen and its actions stay the same.

**Reports, files, integrations, company sign-in?** The first three are ordinary work here, the last one needs setting up:

- a slow report runs in the background while the screen stays usable, and can be stopped (`run`);
- file upload with progress is one declaration and a file field (`upload`);
- background and scheduled jobs are in the starter (Oban), with retries;
- a full change log, soft delete and money amounts are ready Ash packages, added when the product needs them;
- sign-in through Google or another OAuth provider is supported by Ash Authentication, but set up by hand: the one command of the starter
  adds only email and password.

There is nothing ready for exporting to Excel or PDF: the agent writes that with a library, as on any stack.

**Row-level security in PostgreSQL also keeps the rule in one place.** Yes, and it is a good idea. It decides about rows. Here the same
rule also decides who may call an action, gives the refusal in words, and is covered by the table test above.

**What happens when Onefire changes?** Your project is an ordinary Phoenix app with its own copy of everything, and it does not depend on this repo to
run. The flip side: improvements to the starter do not arrive by themselves. Libraries are updated as in any Elixir
project, and the screen library is pinned to an exact commit.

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

Without the last line it asks you questions first, one at a time. With it, it takes its own recommendations and may only ask you to confirm.
Then:

1. `/ash-bootstrap` makes the project: it runs, it is tested, and it builds into a release.
2. In a new session inside the project, `/next-slice` builds one feature: from the database to the screen,
   checked, looked at in a browser, committed. Repeat.

Have an app already? `/replatform-to-ash` reads its code and writes down what it does; then the same two commands move it
feature by feature. Every command, the checks and the files: [the guide](docs/guide.md).

## What is in the box

- **A project that is ready on day one:** about half a minute from the command to a running app that passes its checks.
- **Sign-in** by email and password, added with one command when the product needs it.
- **UI components** (shadcn-vue, Tailwind), and a way to give each product its own look, so that they do not all
  look the same.
- **Eyes for the agent:** it opens pages, with sign-in as any user, takes screenshots and reads browser errors.
- **A second opinion:** after every feature a fresh agent that did not write the code tries to break it.
- **A release:** a Docker image with a Swarm stack, or a systemd service for a plain server. For Kubernetes the agent writes the manifests.

Underneath: [Elixir](https://elixir-lang.org) and [Phoenix](https://phoenixframework.org) (the server),
[Ash](https://ash-hq.org) (data, actions and permissions in one declaration), [LiveVue](https://github.com/Valian/live_vue) and
[`ash_live_vue`](https://github.com/Egorrko/ash_live_vue) (the Vue screens on top). Onefire puts them together for agents and adds the
checks, the skills and the starter.

## When not to take it

- **It must work offline.** A screen needs its server. A short break is fine, a day without a network is not.
- **The server is far from people.** A click goes to the server and back. An edit or a deletion can be shown at once and
  taken back if it is refused (`instant: true`), but everything else feels the distance.
- **You need a native mobile app,** or a public API is the product. Ash can serve an API, but this starter does not set one up.
- **It is a site of articles.** A static generator is simpler.
- **People on your team review every line by hand, and none of them wants to learn Elixir.** If agents write and the checks
  review, this matters much less, but somebody still has to understand the system when it breaks.

It is young: names and options still change, and the screen library has one author. macOS is not supported yet.

## License

MIT
