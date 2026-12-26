defmodule AppTemplateWeb.UserAuth do
  @moduledoc """
  Which pages need a person. A page behind the sign-in stands in the router in the scope of
  `:signed_in`: the plug stops the request and remembers where it was going, `on_mount` stops the
  socket, which comes without the plugs. The person is `@current_user`, the actor of every action.

  An open page outlives the request that let it in, so it asks whether its session still lives: when
  `sessions_ended/1` says so, and every 30 seconds for what ended past the pages.
  """
  @behaviour Plug

  use AppTemplateWeb, :verified_routes

  import Phoenix.Controller, only: [current_path: 1, redirect: 2]

  alias AppTemplate.Accounts

  alias Phoenix.LiveView

  @check_every to_timeout(second: 30)

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%{assigns: %{current_user: %{}}} = conn, _opts), do: conn

  def call(conn, _opts) do
    # only a page can be opened again after the sign-in
    params = if conn.method == "GET", do: [return_to: current_path(conn)], else: []
    conn |> redirect(to: ~p"/sign-in?#{params}") |> Plug.Conn.halt()
  end

  def on_mount(:signed_in, _params, session, socket) do
    user = socket.assigns.current_user

    cond do
      user == nil -> {:halt, LiveView.redirect(socket, to: ~p"/sign-in")}
      LiveView.connected?(socket) -> {:cont, watch(socket, user, session["user_token"])}
      true -> {:cont, socket}
    end
  end

  def on_mount(:signed_out, params, _session, socket) do
    if socket.assigns.current_user,
      do: {:halt, LiveView.redirect(socket, to: return_to(params))},
      else: {:cont, socket}
  end

  @doc "Some sessions of this person have ended: the open pages of those go to the sign-in now."
  def sessions_ended(user),
    do: Phoenix.PubSub.broadcast(AppTemplate.PubSub, "sessions:#{user.id}", :check_session)

  defp watch(socket, user, token) do
    Phoenix.PubSub.subscribe(AppTemplate.PubSub, "sessions:#{user.id}")
    :timer.send_interval(@check_every, :check_session)

    LiveView.attach_hook(socket, :session, :handle_info, fn
      :check_session, socket ->
        if Accounts.session_ended?(token),
          do: {:halt, LiveView.redirect(socket, to: ~p"/sign-in")},
          else: {:halt, socket}

      _message, socket ->
        {:cont, socket}
    end)
  end

  @doc "Where a person goes after the sign-in: the page they asked for, of this site only."
  def return_to(%{"return_to" => "/" <> rest = path}) do
    # a browser reads "\" as "/", and Phoenix raises on it anywhere in the path
    if String.starts_with?(rest, "/") or path =~ ~r/[[:cntrl:]\\]/, do: ~p"/", else: path
  end

  def return_to(_params), do: ~p"/"
end
