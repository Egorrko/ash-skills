defmodule AppTemplateWeb.CSPTest do
  use AppTemplateWeb.ConnCase, async: true

  test "a page carries a strict policy whose nonce its inline script has", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    [policy] = get_resp_header(conn, "content-security-policy")
    [_, nonce] = Regex.run(~r/'nonce-([^']+)'/, policy)

    assert policy =~ "script-src 'self' 'nonce-"
    refute policy =~ "unsafe-eval"
    refute policy =~ ~r/script-src[^;]*unsafe-inline/
    assert policy =~ "object-src 'none'"
    assert policy =~ "frame-ancestors 'self'"

    # every inline script of the page carries the nonce
    scripts = Regex.scan(~r/<script[^>]*>/, html) |> List.flatten()
    assert scripts != []
    for tag <- scripts, not (tag =~ ~r/\ssrc=/), do: assert(tag =~ ~s(nonce="#{nonce}"))
  end

  test "each request has its own nonce", %{conn: conn} do
    nonces =
      for _ <- 1..2 do
        [policy] = conn |> get(~p"/") |> get_resp_header("content-security-policy")
        Regex.run(~r/'nonce-([^']+)'/, policy) |> List.last()
      end

    assert Enum.uniq(nonces) == nonces
  end
end
