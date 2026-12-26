defmodule AppTemplateWeb.SignInLive do
  @moduledoc "The page of the sign-in. Its form goes to `AppTemplateWeb.AuthController`."
  use AppTemplateWeb, :live_view

  @impl true
  def mount(params, _session, socket) do
    # the flash is read once: a reload of the page is clean
    {:ok, assign(socket, back: AppTemplateWeb.UserAuth.return_to(params))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.vue
        email={@flash["email"] || ""}
        refused={@flash["refused"] != nil}
        changed={@flash["changed"] != nil}
        back={@back}
        v-component="SignIn"
      />
    </Layouts.app>
    """
  end
end
