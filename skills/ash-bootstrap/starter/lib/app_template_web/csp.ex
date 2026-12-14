defmodule AppTemplateWeb.CSP do
  @moduledoc """
  The Content-Security-Policy of every page of the `:browser` pipeline: a script runs only
  from this origin or with the page's nonce, so a text that slips through as HTML (a
  description, a name) cannot run a script of its own.

  - **Scripts**: `'self'` and a nonce per request (`@conn.assigns.csp_nonce`; the root
    layout's inline script, the Vite tags, LiveDashboard and Oban Web carry it). No
    `'unsafe-inline'`, no `'unsafe-eval'`.
  - **Styles**: `'self'` and `'unsafe-inline'`: Vue sets `style`, and a style cannot run
    code.
  - **Images**: `'self'`, `data:`, `blob:`. **Connections**: `'self'` (the LiveView
    socket). Frames: only this origin may embed a page (`frame-ancestors 'self'`).

  `config :app_template, AppTemplateWeb.CSP`: `mode` is `:enforce` (prod, test), `:report_only`
  (dev: a violation is a console error and nothing breaks; Plug.Debugger's error page has
  inline scripts) or `:off`. `sources`: origins added to scripts, styles, fonts, images and
  connections: the Vite dev server in dev (dev.exs).
  """
  @behaviour Plug

  import Plug.Conn

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    settings = Application.get_env(:app_template, __MODULE__, [])

    case Keyword.get(settings, :mode, :enforce) do
      :off ->
        conn

      mode ->
        nonce = 18 |> :crypto.strong_rand_bytes() |> Base.encode64()

        conn
        |> assign(:csp_nonce, nonce)
        |> put_resp_header(header(mode), policy(nonce, Keyword.get(settings, :sources, [])))
    end
  end

  defp header(:report_only), do: "content-security-policy-report-only"
  defp header(_enforce), do: "content-security-policy"

  @doc "The policy of a page with `nonce`; `sources` are the extra origins (moduledoc)."
  @spec policy(String.t(), [String.t()]) :: String.t()
  def policy(nonce, sources \\ []) do
    [
      {"default-src", ["'self'"]},
      {"script-src", ["'self'", "'nonce-#{nonce}'" | sources]},
      {"style-src", ["'self'", "'unsafe-inline'" | sources]},
      {"img-src", ["'self'", "data:", "blob:" | sources]},
      {"font-src", ["'self'", "data:" | sources]},
      {"connect-src", ["'self'" | sources]},
      {"worker-src", ["'self'", "blob:"]},
      {"object-src", ["'none'"]},
      {"base-uri", ["'self'"]},
      {"form-action", ["'self'"]},
      {"frame-ancestors", ["'self'"]}
    ]
    |> Enum.map_join("; ", fn {name, values} -> Enum.join([name | values], " ") end)
  end
end
