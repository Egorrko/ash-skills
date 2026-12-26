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
