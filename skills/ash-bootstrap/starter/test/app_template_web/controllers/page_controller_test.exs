defmodule AppTemplateWeb.PageControllerTest do
  use AppTemplateWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Phoenix LiveView with Vue components, on Ash."
  end
end
