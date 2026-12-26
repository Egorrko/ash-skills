defmodule AppTemplateWeb.DeadRenderTest do
  @moduledoc """
  The first, dead render of every screen answers 200 and carries each Vue component's
  mount point with its props, and no Vue HTML: there is no server render
  (`config :live_vue, ssr: false`), the browser draws the components. A new screen goes into
  the list below.
  """
  use AppTemplateWeb.ConnCase, async: true

  defp rendered(conn, path) do
    html = conn |> get(path) |> html_response(200)
    refute html =~ ~s(data-ssr="true"), "#{path}: a server render"
    html
  end

  test "pages without Vue answer the dead render", %{conn: conn} do
    for path <- ["/"], do: rendered(conn, path)
  end

  test "screens answer the dead render with their Vue mount points", %{conn: conn} do
    for {path, component} <- [{"/dev/vue_demo", "VueDemo"}, {"/dev/ui", "UiStore"}] do
      html = rendered(conn, path)
      assert html =~ ~s(data-name="#{component}"), "#{path}: no mount point of #{component}"
      assert html =~ ~s(data-ssr="false"), "#{path}: a server render"
    end
  end

  test "bin/walk is told the project's own pages, those without a parameter", %{conn: conn} do
    paths = conn |> get("/dev/ui/pages") |> json_response(200)
    assert "/" in paths
    assert "/dev/vue_demo" in paths
    refute Enum.any?(paths, &(&1 =~ ~r"[:*]|^/oban|^/dev/dashboard"))
  end
end
