defmodule AppTemplateWeb.UserAuth do
  @moduledoc """
  Which pages need a person. A page behind the sign-in stands in the router in the scope of
  `:signed_in`: the plug stops the request and remembers where it was going, `on_mount` stops the
  socket, which comes without the plugs. The person is `@current_user`, the actor of every action.
  """
  @behaviour Plug

  use AppTemplateWeb, :verified_routes

  import Phoenix.Controller, only: [current_path: 1, redirect: 2]

  alias Phoenix.LiveView

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%{assigns: %{current_user: %{}}} = conn, _opts), do: conn

  def call(conn, _opts) do
    # only a page can be opened again after the sign-in
    params = if conn.method == "GET", do: [return_to: current_path(conn)], else: []
    conn |> redirect(to: ~p"/sign-in?#{params}") |> Plug.Conn.halt()
  end

  def on_mount(:signed_in, _params, _session, socket) do
    if socket.assigns.current_user,
      do: {:cont, socket},
      else: {:halt, LiveView.redirect(socket, to: ~p"/sign-in")}
  end

  def on_mount(:signed_out, params, _session, socket) do
    if socket.assigns.current_user,
      do: {:halt, LiveView.redirect(socket, to: return_to(params))},
      else: {:cont, socket}
  end

  @doc "Where a person goes after the sign-in: the page they asked for, of this site only."
  def return_to(%{"return_to" => "/" <> rest = path}) do
    if String.starts_with?(rest, ["/", "\\"]) or path =~ ~r/[[:cntrl:]]/, do: ~p"/", else: path
  end

  def return_to(_params), do: ~p"/"
end
