defmodule AppTemplateWeb.UiController do
  @moduledoc """
  `/dev/ui`: the parts of the design kit in every variant and state, and the screens of the project
  on their samples (docs/ui.md). All of it is the page's: `assets/vue/dev/UiStore.vue`. Not a
  LiveView: the page shows itself in many frames, and each would hold a socket for nothing.
  """
  use AppTemplateWeb, :controller

  def show(conn, _params) do
    conn |> put_view(html: AppTemplateWeb.UiHTML) |> render(:show)
  end

  @doc "What `bin/walk` opens beside the samples: the pages of this project whose path has no parameter."
  def pages(conn, _params) do
    paths =
      for %{verb: :get, path: path} = route <- AppTemplateWeb.Router.__routes__(),
          own?(route),
          not String.contains?(path, [":", "*"]),
          uniq: true,
          do: path

    json(conn, paths)
  end

  # not the dashboards of the libraries, which stand in the same router
  defp own?(%{metadata: %{phoenix_live_view: {view, _action, _opts, _session}}}), do: own?(view)
  defp own?(%{plug: plug}), do: own?(plug)
  defp own?(module) when is_atom(module), do: hd(Module.split(module)) == "AppTemplateWeb"
end

defmodule AppTemplateWeb.UiHTML do
  @moduledoc "The mount point of `/dev/ui`."
  use AppTemplateWeb, :html

  def show(assigns) do
    ~H"""
    <.vue v-component="UiStore" />
    """
  end
end
