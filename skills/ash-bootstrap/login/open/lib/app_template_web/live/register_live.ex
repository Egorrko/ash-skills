defmodule AppTemplateWeb.RegisterLive do
  @moduledoc "The page where a person makes an account. Its form goes to `AppTemplateWeb.AuthController`."
  use AppTemplateWeb, :live_view

  @impl true
  def mount(params, _session, socket) do
    {:ok, assign(socket, back: AppTemplateWeb.UserAuth.return_to(params))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.vue
        email={@flash["email"] || ""}
        refused={@flash["refused"]}
        back={@back}
        v-component="Register"
      />
    </Layouts.app>
    """
  end
end
