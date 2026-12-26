defmodule AppTemplateWeb.PasswordForm do
  @moduledoc """
  What the forms of the sign-in and of the registration pass before `AppTemplateWeb.AuthController`:
  the shape of what is sent, and how many times. It is before bcrypt, which takes a core for 0.2 s.

  In 15 minutes one address has 50 failed sign-ins, 10 of them into one account, and an account has 100
  from everywhere. A browser that has been in this account has 10 of its own and none of these, so a
  stranger who uses them up does not shut the owner out; a new browser waits.
  """
  @behaviour Plug

  use AppTemplateWeb, :verified_routes

  import Phoenix.Controller, only: [put_flash: 3, redirect: 2]
  import Plug.Conn

  alias AppTemplate.Accounts.{Attempts, PasswordSize}

  require Logger

  @cookie "_app_template_known"
  @email_max 254

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%{method: "POST", path_info: ["auth", "user", "password", phase]} = conn, _opts) do
    case conn.params["user"] do
      %{"email" => email, "password" => password} when is_binary(email) and is_binary(password) ->
        conn = fetch_cookies(conn, encrypted: [@cookie])
        check(conn, limits(phase, conn, plain(email)), phase, password)

      _ ->
        refuse(conn, "form")
    end
  end

  def call(conn, _opts), do: conn

  defp check(conn, limits, phase, password) do
    cond do
      # a registration names the field itself
      phase == "sign_in" and not PasswordSize.fits?(String.trim(password)) -> refuse(conn, "password")
      Attempts.take(limits) -> put_private(conn, :attempts, limits)
      true -> refuse(conn, "too_many")
    end
  end

  # the address is the first: once it is used up, nothing more is written for the emails it tries
  defp limits("sign_in", conn, email) do
    case conn.cookies[@cookie] do
      {^email, browser} -> [{{:browser, browser}, 10}]
      _ -> [{address(conn), 50}, {{address(conn), email}, 10}, {{:email, email}, 100}]
    end
  end

  defp limits(_register, conn, _email), do: [{{:register, address(conn)}, 30}]

  @doc "Somebody is in: the attempt does not count, and the browser is known from now on."
  def passed(conn, user) do
    if List.last(conn.path_info) == "sign_in", do: Attempts.give_back(conn.private.attempts)
    known = {plain(to_string(user.email)), Ash.UUID.generate()}
    year = 365 * 24 * 60 * 60
    put_resp_cookie(conn, @cookie, known, encrypt: true, max_age: year, same_site: "Lax")
  end

  @doc "Back to the page of the form, with a code of what is wrong: the words are the page's."
  def refuse(conn, code) do
    params = Map.take(conn.params, ["return_to"])

    # [open]
    path =
      if List.last(conn.path_info) == "register",
        do: ~p"/register?#{params}",
        else: ~p"/sign-in?#{params}"

    # [/open]
    # [closed]
    path = ~p"/sign-in?#{params}"
    # [/closed]
    conn
    |> put_flash("refused", code)
    |> put_flash("email", typed(conn.params))
    |> redirect(to: path)
    |> halt()
  end

  # the flash is in a cookie, which holds 4 KB
  defp typed(%{"user" => %{"email" => email}}) when is_binary(email) and byte_size(email) <= @email_max, do: email
  defp typed(_params), do: ""

  defp plain(email), do: email |> String.trim() |> String.downcase()

  # Behind PROXY_HOPS proxies it is what the first of them has written: each adds, on the right, whom
  # it saw. What is further to the left came from the browser, which writes there what it likes.
  defp address(conn) do
    hops = Application.get_env(:app_template, :proxy_hops, 0)
    seen = conn |> get_req_header("x-forwarded-for") |> Enum.join(",") |> String.split(",", trim: true)

    if hops == 0 and seen != [],
      do: Logger.warning("PROXY_HOPS is 0 and there is a proxy: all who come through it share the limits of one address")

    with true <- hops > 0,
         text when is_binary(text) <- Enum.at(seen, -hops),
         {:ok, ip} <- text |> String.trim() |> String.to_charlist() |> :inet.parse_strict_address() do
      network(ip)
    else
      _ -> network(conn.remote_ip)
    end
  end

  # an IPv4 on an IPv6 socket is itself; of IPv6 a home has a /64 and may take any address in it
  defp network({0, 0, 0, 0, 0, 0xFFFF, _, _} = ip), do: :inet.ipv4_mapped_ipv6_address(ip)
  defp network({a, b, c, d, _, _, _, _}), do: {a, b, c, d}
  defp network(ip), do: ip
end
