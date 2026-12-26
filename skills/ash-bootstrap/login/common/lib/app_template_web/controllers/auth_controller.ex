defmodule AppTemplateWeb.AuthController do
  @moduledoc """
  Coming in and leaving. A session is a cookie, which only an HTTP answer can set, so the pages send
  plain forms here and not acts. What is refused goes back to the page as a code in the flash: the
  words are the page's, in `assets/vue/login-words.ts`.
  """
  use AppTemplateWeb, :controller
  use AshAuthentication.Phoenix.Controller

  alias AppTemplateWeb.UserAuth

  @impl true
  def success(conn, _activity, user, _token) do
    conn |> store_in_session(user) |> redirect(to: UserAuth.return_to(conn.params))
  end

  @impl true
  # [open]
  def failure(conn, {:password, :register}, reason),
    do: refuse(conn, ~p"/register?#{kept(conn)}", refused_field(reason))

  # [/open]
  # one answer for a wrong password and an unknown email: it does not say who has an account
  def failure(conn, _activity, _reason),
    do: refuse(conn, ~p"/sign-in?#{kept(conn)}", "password")

  @impl true
  def sign_out(conn, _params) do
    conn |> clear_session(:app_template) |> redirect(to: ~p"/sign-in")
  end

  defp refuse(conn, path, field) do
    conn
    |> put_flash("refused", field)
    |> put_flash("email", email(conn.params))
    |> redirect(to: path)
  end

  defp kept(conn), do: Map.take(conn.params, ["return_to"])

  defp email(%{"user" => %{"email" => email}}) when is_binary(email), do: email
  defp email(_params), do: ""
  # [open]

  defp refused_field(%{caused_by: reason}), do: refused_field(reason)

  defp refused_field(%{errors: errors}),
    do: Enum.find_value(errors, "form", &(Map.get(&1, :field) && to_string(&1.field)))

  defp refused_field(_reason), do: "form"
  # [/open]
end
