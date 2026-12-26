defmodule AppTemplateWeb.AuthController do
  @moduledoc """
  Coming in and leaving. A session is a cookie, which only an HTTP answer can set, so the pages send
  plain forms here and not acts, through `AppTemplateWeb.PasswordForm`. What is refused goes back to
  the page as a code in the flash: the words are the page's, in `assets/vue/login-words.ts`.
  """
  use AppTemplateWeb, :controller
  use AshAuthentication.Phoenix.Controller

  alias AppTemplate.Accounts
  alias AppTemplateWeb.{PasswordForm, UserAuth}

  @impl true
  def success(conn, _activity, user, token) do
    case Accounts.confirm_session(user, token) do
      :ok ->
        conn
        |> end_session()
        |> store_in_session(user)
        |> PasswordForm.passed(user)
        |> redirect(to: UserAuth.return_to(conn.params))

      :error ->
        PasswordForm.refuse(conn, "password")
    end
  end

  @impl true
  # [open]
  def failure(conn, {:password, :register}, reason),
    do: PasswordForm.refuse(conn, refused_field(reason))

  # [/open]
  # one answer for a wrong password and an unknown email: it does not say who has an account
  def failure(conn, _activity, _reason), do: PasswordForm.refuse(conn, "password")

  @impl true
  def sign_out(conn, _params), do: conn |> end_session() |> redirect(to: ~p"/sign-in")

  # the session of before, which a sign-in over it ends too
  defp end_session(conn) do
    conn = clear_session(conn, :app_template)
    if user = conn.assigns.current_user, do: UserAuth.sessions_ended(user)
    conn
  end
  # [open]

  # "taken" is the unique index; anything else of the email is its format
  defp refused_field(%{caused_by: reason}), do: refused_field(reason)

  defp refused_field(%{errors: errors}) do
    case Enum.find(errors, &Map.get(&1, :field)) do
      nil -> "form"
      %Ash.Error.Changes.InvalidAttribute{field: :email, private_vars: [_ | _]} -> "taken"
      %{field: field} -> to_string(field)
    end
  end

  defp refused_field(_reason), do: "form"
  # [/open]
end
