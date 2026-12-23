defmodule AppTemplateWeb.VueDemoLiveTest do
  @moduledoc "The pattern of a screen's test: its acts, called as the page calls them."
  use AppTemplateWeb.ConnCase, async: false

  import AshLiveVue.Test, only: [act: 3]
  import Phoenix.LiveViewTest

  alias Ash.DataLayer.Ets
  alias AppTemplateWeb.VueDemo
  alias AppTemplateWeb.VueDemo.Todo

  setup %{conn: conn} do
    # the demo keeps its records in memory, nothing puts them back; a real resource is in the
    # sandbox of the database
    on_exit(fn -> Ets.stop(Todo) end)
    {:ok, view, _html} = live(conn, "/dev/vue_demo")
    %{view: view}
  end

  test "a todo is added, completed and deleted", %{view: view} do
    assert %{ok: true, data: %{"id" => id}} = act(view, :add_todo, %{text: "Write a screen"})
    assert %{ok: true} = act(view, :complete_todo, %{id: id, completed: true})
    assert [%{id: ^id, completed: true}] = VueDemo.list_todos!()
    # what the page is given now; the HTML of the view is only the mount point
    assert [%{"text" => "Write a screen"}] =
             LiveVue.Test.get_vue(view, name: "VueDemo").props["todos"]

    assert %{ok: true, data: nil} = act(view, :delete_todo, %{id: id})
    assert VueDemo.list_todos!() == []
  end

  test "a refusal names the input", %{view: view} do
    assert %{ok: false, field: "text"} =
             act(view, :add_todo, %{text: String.duplicate("x", 51)})
  end

  test "the screen takes anything", %{conn: conn, view: view} do
    %{ok: true} = act(view, :add_todo, %{text: "Milk"})
    AshLiveVue.Fuzz.check!(fn -> live(conn, "/dev/vue_demo") end)
  end
end
