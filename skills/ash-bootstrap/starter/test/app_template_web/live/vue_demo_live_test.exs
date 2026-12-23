defmodule AppTemplateWeb.VueDemoLiveTest do
  @moduledoc "The pattern of a screen's test: its acts, called as the page calls them."
  use AppTemplateWeb.ConnCase, async: false

  import AshLiveVue.Test, only: [act: 3]
  import Phoenix.LiveViewTest

  alias AppTemplateWeb.VueDemo

  setup %{conn: conn} do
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
end
