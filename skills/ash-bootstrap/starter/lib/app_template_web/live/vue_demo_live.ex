defmodule AppTemplateWeb.VueDemoLive do
  @moduledoc "The pattern of a screen: what it shows is `data`, what a person does is `act`."
  use AppTemplateWeb, :live_view
  use AshLiveVue

  alias AppTemplateWeb.VueDemo
  alias AppTemplateWeb.VueDemo.Todo

  data :todos, &todos/1, on: [Todo]

  # once: true too, when the resource is in the database and the screen has a current_user
  act :add_todo, Todo, :create
  act :complete_todo, Todo, :complete, instant: true
  act :delete_todo, Todo, :destroy, instant: true

  @impl true
  def mount(_params, _session, socket), do: {:ok, AshLiveVue.load(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.vue todos={@todos} v-component="VueDemo" />
    </Layouts.app>
    """
  end

  defp todos(assigns) do
    with {:ok, todos} <-
           VueDemo.list_todos(actor: assigns[:current_user], query: [sort: [inserted_at: :asc]]) do
      {:ok, Enum.map(todos, &%{id: &1.id, text: &1.text, completed: &1.completed})}
    end
  end
end
