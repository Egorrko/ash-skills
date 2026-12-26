defmodule AppTemplateWeb.AccountLive do
  @moduledoc "A person's own page: who is signed in, another password, leaving."
  use AppTemplateWeb, :live_view
  use AshLiveVue

  alias AppTemplate.Accounts.User

  # it ends every session of the person, this one too
  act :change_password, User, :change_password, then: &sign_in_again/2

  @impl true
  def mount(_params, _session, socket), do: {:ok, AshLiveVue.load(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.vue user={user(@current_user)} v-component="Account" />
    </Layouts.app>
    """
  end

  defp user(user), do: %{id: user.id, email: to_string(user.email)}

  defp sign_in_again(_answer, socket) do
    AppTemplateWeb.UserAuth.sessions_ended(socket.assigns.current_user)
    socket |> put_flash("changed", "yes") |> redirect(to: ~p"/sign-in")
  end
end
