defmodule AppTemplateWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use AppTemplateWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://phoenix.hexdocs.pm/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <main class="min-h-dvh px-4 py-10 sm:px-6 lg:px-8">
      {render_slot(@inner_block)}
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  The look of the page (`assets/css/looks/<name>.css`, docs/ui.md): the project's one, from
  `config :app_template, :look`; where the dev routes are, `?look=<name>` tries another on any page.
  """
  def look(conn), do: preview(conn, "look", Application.fetch_env!(:app_template, :look))

  # `?theme=dark` too: a screenshot of either theme without touching the stored choice
  if Application.compile_env(:app_template, :dev_routes) do
    defp preview(conn, name, default), do: conn.query_params[name] || default
  else
    defp preview(_conn, _name, default), do: default
  end

  @doc """
  The URL of a built asset for `PhoenixVite.Components.assets` in the root layout.

  Dev: the Vite server's absolute URL; a page opened from another machine by its tailnet
  address (*.ts.net) takes the dev server's tailnet port (`VITE_TAILNET_PORT`, dev.exs),
  since localhost there is that machine's own. Release: a relative path, so the page works
  under any host it is opened by (loopback, localhost, tailnet, public); an absolute URL to
  another host is a cross-origin module script, and the browser blocks it.
  """
  def asset_url(conn, path) do
    cond do
      not PhoenixVite.Components.has_vite_watcher?(AppTemplateWeb.Endpoint) ->
        static_path(conn, path)

      base = tailnet_vite(conn) ->
        base <> path

      true ->
        static_url(conn, path)
    end
  end

  defp tailnet_vite(conn) do
    port = Application.get_env(:app_template, :vite_tailnet_port)

    if is_binary(port) and port != "" and String.ends_with?(conn.host, ".ts.net"),
      do: "https://#{conn.host}:#{port}"
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end
end
