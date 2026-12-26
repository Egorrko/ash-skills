# Week four: the whole change

The [README](../README.md#week-four) shows the numbers of this commit. Here is all of its product code, to read or to compare
with the same request on your stack.

> We are opening a second restaurant. Waiters and cooks see only the orders of their own place. A manager sees both and
> changes nothing. A waiter can cancel an order, but only while it is still cooking, even if the cook presses Ready at the
> same moment. And I want to see who did what on each order, and when.

It was written by an agent (Claude Opus 5.6, 10 minutes from the request to the commit) on top of the app from the README, after the rights test was added to it, and passed `mix precommit`.

## Every file of the commit

Lines added, lines removed:

```
2	1	CLAUDE.md
2	0	assets/lib/screens/orders-live.ts
26	3	assets/vue/Orders.sample.ts
28	3	assets/vue/Orders.vue
46	3	assets/vue/contract.json
33	1	assets/vue/contract.types.json
4	14	dev/kitchen_web/dev_login_controller.ex
3	1	docs/product/README.md
1	1	lib/kitchen/orders.ex
40	6	lib/kitchen/orders/order.ex
4	2	lib/kitchen/staff.ex
37	0	lib/kitchen/staff/place.ex
14	4	lib/kitchen/staff/user.ex
8	1	lib/kitchen_web/controllers/page_html/home.html.heex
26	3	lib/kitchen_web/live/orders_live.ex
112	0	priv/repo/migrations/20261226173504_add_places_and_history.exs
40	8	priv/repo/seeds.exs
192	0	priv/resource_snapshots/repo/orders/20261226173505.json
60	0	priv/resource_snapshots/repo/places/20261226173506.json
105	0	priv/resource_snapshots/repo/users/20261226173507.json
48	0	test/kitchen/orders_at_once_test.exs
64	17	test/kitchen/orders_test.exs
34	7	test/kitchen_web/live/orders_live_test.exs
31	9	test/kitchen_web/rights_test.exs
10	6	test/rights.txt
5	5	test/support/staff.ex
```

Product code: `lib/` and `Orders.vue`, 158 lines in 8 files. Generated: the migration (about 13 of its lines, which move the old orders to
the first place, are by hand), the snapshots, the two contracts and `orders-live.ts`, 550 lines. Tests: 192. The rest is demo data and docs.

## Who can see and do what

`test/rights.txt`, written by a test and read by a person before the commit. `unseen` is an order the person was never shown;
the test sends its id anyway.

```
# Who sees what and may call which act (AshLiveVue.Rights), written by a test
# sees: it was in the props of the page, with the {fields}; unnamed: a record the test has no name for
# A name in an address, or after "id: ", is a record of the test whose id the person has sent

KitchenWeb.OrdersLive
waiter   cook     other_waiter  manager  nobody
yes      yes      yes           yes      no page  open /orders
sees     sees     -             sees     no page  orders, ramen  {dish, history.at, history.what, history.who, id, place, status, table}
-        -        sees          sees     no page  orders, other_tart  {dish, history.at, history.what, history.who, id, place, status, table}
sees     sees     sees          sees     no page  role
yes      no       yes           no       no page  add_order  Order.create(table, dish)
no       yes      unseen        no       no page  mark_ready  Order.mark_ready(id)
unseen   unseen   no            no       no page  mark_ready, id: other_tart  Order.mark_ready(id)
yes      no       unseen        no       no page  cancel  Order.cancel(id)
unseen   unseen   yes           no       no page  cancel, id: other_tart  Order.cancel(id)
```

## Ready and Cancel at the same moment

The test that presses each button eight times compares a button with itself. Two different buttons need a test of their own:

```elixir
defmodule Kitchen.OrdersAtOnceTest do
  @moduledoc """
  A cook and a waiter press at the same moment. The sandbox has one connection for a test, and on one
  nothing happens at once: here each has their own, what they write is committed and deleted after.
  """
  use ExUnit.Case, async: false

  import Kitchen.StaffHelpers

  alias Ecto.Adapters.SQL.Sandbox
  alias Kitchen.Orders.Order
  alias Kitchen.Repo
  alias Kitchen.Staff.{Place, User}

  setup do
    on_exit(fn ->
      Sandbox.unboxed_run(Repo, fn ->
        for table <- [Order, User, Place], do: Repo.delete_all(table)
      end)
    end)
  end

  test "of ready and cancel exactly one goes through" do
    {cook, waiter, order} =
      Sandbox.unboxed_run(Repo, fn ->
        place = place("Harbour")
        waiter = person("Mia", :waiter, place)
        order = Ash.create!(Order, %{table: 7, dish: "Ramen"}, actor: waiter)
        {person("Leo", :cook, place), waiter, order}
      end)

    # both have the order on the screen, still cooking
    results =
      [mark_ready: cook, cancel: waiter]
      |> Enum.map(fn {action, actor} -> Task.async(fn -> press(order, action, actor) end) end)
      |> Task.await_many()

    assert [%{status: status}] = for({:ok, order} <- results, do: order)
    assert [%Ash.Error.Invalid{}] = for({:error, error} <- results, do: error)

    assert %{status: ^status} =
             Sandbox.unboxed_run(Repo, fn -> Ash.reload!(order, authorize?: false) end)
  end

  defp press(order, action, actor) do
    Sandbox.unboxed_run(Repo, fn -> Ash.update(order, %{}, action: action, actor: actor) end)
  end
end
```

## The product code

The five lines about `deferrable` in `user.ex` are there for the eight-times test and not for the product: it empties the tables in an order that
the foreign key does not allow.

```diff
diff --git a/assets/vue/Orders.vue b/assets/vue/Orders.vue
index ea5a4d9..38413b5 100644
--- a/assets/vue/Orders.vue
+++ b/assets/vue/Orders.vue
@@ -7,10 +7,20 @@ import { Item, ItemContent, ItemGroup, ItemTitle } from "@/components/ui/item"
 import { useNew, useScreen } from "@/lib/screens/screen"
 import { ordersLive } from "@/lib/screens/orders-live"
 
-type Order = { id: string; table: number; dish: string; status: "cooking" | "ready" }
-const props = defineProps<{ role: "waiter" | "cook"; orders: Order[] }>()
+type Step = { what: "added" | "ready" | "cancelled"; who: string | null; at: string }
+type Order = {
+  id: string
+  place: string
+  table: number
+  dish: string
+  status: "cooking" | "ready" | "cancelled"
+  history: Step[]
+}
+const props = defineProps<{ role: "waiter" | "cook" | "manager"; orders: Order[] }>()
 const { data, act, error } = useScreen(ordersLive, props)
 const form = useNew(act.add_order, () => ({ table: 1, dish: "" }))
+const words = { added: "Added", ready: "Ready", cancelled: "Cancelled" }
+const time = (at: string) => new Date(at).toLocaleString([], { dateStyle: "short", timeStyle: "short" })
 </script>
 
 <template>
@@ -34,12 +44,27 @@ const form = useNew(act.add_order, () => ({ table: 1, dish: "" }))
     <ItemGroup v-else class="gap-3">
       <Item v-for="order in data.orders" :key="order.id" role="listitem" variant="outline">
         <ItemContent>
-          <span class="text-sm text-muted-foreground">Table {{ order.table }}</span>
+          <span class="text-sm text-muted-foreground">
+            <template v-if="role === 'manager'">{{ order.place }}, </template>Table {{ order.table }}
+          </span>
           <ItemTitle><h2 class="text-2xl">{{ order.dish }}</h2></ItemTitle>
+          <ul class="text-sm text-muted-foreground">
+            <li v-for="step in order.history" :key="step.what">
+              {{ words[step.what] }}<template v-if="step.who"> by {{ step.who }}</template>, {{ time(step.at) }}
+            </li>
+          </ul>
         </ItemContent>
         <Badge v-if="order.status === 'ready'" variant="success">Ready</Badge>
+        <Badge v-else-if="order.status === 'cancelled'" variant="destructive">Cancelled</Badge>
         <Button v-else-if="role === 'cook'" @click="act.mark_ready({ id: order.id })">Ready</Button>
         <Badge v-else variant="outline">Cooking</Badge>
+        <Button
+          v-if="role === 'waiter' && order.status === 'cooking'"
+          variant="outline"
+          @click="act.cancel({ id: order.id })"
+        >
+          Cancel
+        </Button>
       </Item>
     </ItemGroup>
   </div>
diff --git a/lib/kitchen/orders.ex b/lib/kitchen/orders.ex
index 8ddc46d..79b951e 100644
--- a/lib/kitchen/orders.ex
+++ b/lib/kitchen/orders.ex
@@ -1,6 +1,6 @@
 defmodule Kitchen.Orders do
   @moduledoc "What the guests have ordered."
-  use Boundary, deps: [], exports: [Order]
+  use Boundary, deps: [Kitchen.Staff], exports: [Order]
   use Ash.Domain
 
   resources do
diff --git a/lib/kitchen/orders/order.ex b/lib/kitchen/orders/order.ex
index 9a457a6..e59a2b2 100644
--- a/lib/kitchen/orders/order.ex
+++ b/lib/kitchen/orders/order.ex
@@ -1,30 +1,51 @@
 defmodule Kitchen.Orders.Order do
-  @moduledoc "One dish for one table: a waiter adds it, a cook marks it ready."
+  @moduledoc "One dish for one table: a waiter adds it, then a cook marks it ready or a waiter cancels it."
   use Ash.Resource,
     domain: Kitchen.Orders,
     data_layer: AshPostgres.DataLayer,
     authorizers: [Ash.Policy.Authorizer],
     notifiers: [AshLiveVue.Notifier]
 
+  alias Kitchen.Staff.{Place, User}
+
   postgres do
     table "orders"
     repo Kitchen.Repo
   end
 
   actions do
-    defaults [:read, create: [:table, :dish]]
+    defaults [:read]
 
+    create :create do
+      primary? true
+      accept [:table, :dish]
+      change set_attribute(:place_id, actor(:place_id))
+      change relate_actor(:added_by)
+    end
+
+    # the filter is a condition of the UPDATE: of a cook and a waiter who press at once, one gets through
     update :mark_ready do
+      change filter(expr(status == :cooking))
       change set_attribute(:status, :ready)
+      change set_attribute(:closed_at, &DateTime.utc_now/0)
+      change relate_actor(:closed_by)
+    end
+
+    update :cancel do
+      change filter(expr(status == :cooking))
+      change set_attribute(:status, :cancelled)
+      change set_attribute(:closed_at, &DateTime.utc_now/0)
+      change relate_actor(:closed_by)
     end
   end
 
   policies do
-    policy action(:read) do
-      authorize_if actor_present()
+    policy action_type([:read, :update]) do
+      authorize_if expr(place_id == ^actor(:place_id))
+      authorize_if actor_attribute_equals(:role, :manager)
     end
 
-    policy action(:create) do
+    policy action([:create, :cancel]) do
       authorize_if actor_attribute_equals(:role, :waiter)
     end
 
@@ -37,7 +58,20 @@ defmodule Kitchen.Orders.Order do
     uuid_primary_key :id
     attribute :table, :integer, allow_nil?: false, public?: true, constraints: [min: 1]
     attribute :dish, :string, allow_nil?: false, public?: true, constraints: [max_length: 60]
-    attribute :status, :atom, default: :cooking, constraints: [one_of: [:cooking, :ready]]
+
+    attribute :status, :atom,
+      default: :cooking,
+      constraints: [one_of: [:cooking, :ready, :cancelled]]
+
     create_timestamp :added_at
+    attribute :closed_at, :utc_datetime_usec
+  end
+
+  relationships do
+    belongs_to :place, Place, allow_nil?: false
+    # nil on the orders from before the names were kept
+    belongs_to :added_by, User
+    # who marked it ready or cancelled it
+    belongs_to :closed_by, User
   end
 end
diff --git a/lib/kitchen/staff.ex b/lib/kitchen/staff.ex
index 31f9088..eda3c35 100644
--- a/lib/kitchen/staff.ex
+++ b/lib/kitchen/staff.ex
@@ -1,9 +1,11 @@
 defmodule Kitchen.Staff do
-  @moduledoc "The people of the restaurant."
-  use Boundary, deps: [], exports: [User]
+  @moduledoc "The places of the restaurant and the people who work there."
+  use Boundary, deps: [], exports: [Place, User]
   use Ash.Domain
 
   resources do
+    resource Kitchen.Staff.Place
+
     resource Kitchen.Staff.User do
       define :get_user, action: :read, get_by: :id
     end
diff --git a/lib/kitchen/staff/place.ex b/lib/kitchen/staff/place.ex
new file mode 100644
index 0000000..8f9b99b
--- /dev/null
+++ b/lib/kitchen/staff/place.ex
@@ -0,0 +1,37 @@
+defmodule Kitchen.Staff.Place do
+  @moduledoc "One restaurant of the owner: its waiters and cooks see only its orders."
+  use Ash.Resource,
+    domain: Kitchen.Staff,
+    data_layer: AshPostgres.DataLayer,
+    authorizers: [Ash.Policy.Authorizer]
+
+  postgres do
+    table "places"
+    repo Kitchen.Repo
+  end
+
+  actions do
+    defaults [:read, create: [:name]]
+  end
+
+  policies do
+    # the name of a place is on its door
+    policy action(:read) do
+      authorize_if always()
+    end
+
+    # nobody opens a place from a page: the seeds add them in development
+    policy action(:create) do
+      forbid_if always()
+    end
+  end
+
+  attributes do
+    uuid_primary_key :id
+    attribute :name, :string, allow_nil?: false, public?: true
+  end
+
+  identities do
+    identity :unique_name, [:name]
+  end
+end
diff --git a/lib/kitchen/staff/user.ex b/lib/kitchen/staff/user.ex
index 70fe2f9..b11faf7 100644
--- a/lib/kitchen/staff/user.ex
+++ b/lib/kitchen/staff/user.ex
@@ -1,5 +1,5 @@
 defmodule Kitchen.Staff.User do
-  @moduledoc "A person who works here: a waiter or a cook."
+  @moduledoc "A person who works here: a waiter or a cook of one place, or a manager of all."
   use Ash.Resource,
     domain: Kitchen.Staff,
     data_layer: AshPostgres.DataLayer,
@@ -8,10 +8,15 @@ defmodule Kitchen.Staff.User do
   postgres do
     table "users"
     repo Kitchen.Repo
+
+    references do
+      # checked at the commit: AshLiveVue.AtOnce empties the tables by their names, places before users
+      reference :place, deferrable: :initially
+    end
   end
 
   actions do
-    defaults [:read, create: [:name, :role]]
+    defaults [:read, create: [:name, :role, :place_id]]
   end
 
   policies do
@@ -20,7 +25,7 @@ defmodule Kitchen.Staff.User do
       authorize_if always()
     end
 
-    # nobody hires from a page: /dev/login adds people in development
+    # nobody hires from a page: the seeds add people in development
     policy action(:create) do
       forbid_if always()
     end
@@ -33,7 +38,12 @@ defmodule Kitchen.Staff.User do
     attribute :role, :atom,
       allow_nil?: false,
       public?: true,
-      constraints: [one_of: [:waiter, :cook]]
+      constraints: [one_of: [:waiter, :cook, :manager]]
+  end
+
+  relationships do
+    # a manager has none
+    belongs_to :place, Kitchen.Staff.Place, public?: true
   end
 
   identities do
diff --git a/lib/kitchen_web/controllers/page_html/home.html.heex b/lib/kitchen_web/controllers/page_html/home.html.heex
index 95f2066..e0d8b61 100644
--- a/lib/kitchen_web/controllers/page_html/home.html.heex
+++ b/lib/kitchen_web/controllers/page_html/home.html.heex
@@ -8,7 +8,14 @@
 
   <nav :if={Application.get_env(:kitchen, :dev_routes)} class="flex flex-wrap gap-3">
     <a
-      :for={{name, words} <- [{"mia", "Mia, waiter"}, {"leo", "Leo, cook"}]}
+      :for={
+        {name, words} <- [
+          {"mia", "Mia, waiter"},
+          {"leo", "Leo, cook"},
+          {"zoe", "Zoe, waiter of the other place"},
+          {"nina", "Nina, manager"}
+        ]
+      }
       href={"/dev/login/#{name}"}
       class="inline-flex h-control items-center rounded-control bg-primary px-4 text-sm font-medium text-primary-foreground hover:bg-primary/90"
     >
diff --git a/lib/kitchen_web/live/orders_live.ex b/lib/kitchen_web/live/orders_live.ex
index 99e8781..73b806c 100644
--- a/lib/kitchen_web/live/orders_live.ex
+++ b/lib/kitchen_web/live/orders_live.ex
@@ -1,14 +1,16 @@
 defmodule KitchenWeb.OrdersLive do
-  @moduledoc "The orders of the restaurant, the same for the waiter and the cook."
+  @moduledoc "The orders of a place for its waiters and cooks, of every place for a manager."
   use KitchenWeb, :live_view
   use AshLiveVue
 
   alias Kitchen.Orders
   alias Kitchen.Orders.Order
 
+  # not `{Order, place_id: ...}`: that hears one place, and a manager has to hear them all
   data :orders, &orders/1, on: [Order]
   act :add_order, Order, :create, once: true
   act :mark_ready, Order, :mark_ready, once: true
+  act :cancel, Order, :cancel, once: true
 
   @impl true
   def mount(_params, _session, socket), do: {:ok, AshLiveVue.load(socket)}
@@ -23,7 +25,28 @@ defmodule KitchenWeb.OrdersLive do
   end
 
   defp orders(%{current_user: user}) do
-    with {:ok, orders} <- Orders.list_orders(actor: user, query: [sort: [added_at: :desc]]),
-         do: {:ok, Enum.map(orders, &Map.take(&1, [:id, :table, :dish, :status]))}
+    with {:ok, orders} <-
+           Orders.list_orders(
+             actor: user,
+             load: [:place, :added_by, :closed_by],
+             query: [sort: [added_at: :desc]]
+           ),
+         do: {:ok, Enum.map(orders, &row/1)}
   end
+
+  defp row(order) do
+    order
+    |> Map.take([:id, :table, :dish, :status])
+    |> Map.merge(%{place: order.place.name, history: history(order)})
+  end
+
+  defp history(order) do
+    added = step(:added, order.added_by, order.added_at)
+
+    if order.closed_at,
+      do: [added, step(order.status, order.closed_by, order.closed_at)],
+      else: [added]
+  end
+
+  defp step(what, user, at), do: %{what: what, who: user && user.name, at: at}
 end
```
