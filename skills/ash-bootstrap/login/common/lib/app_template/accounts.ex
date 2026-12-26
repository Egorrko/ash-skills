defmodule AppTemplate.Accounts do
  @moduledoc """
  The people of the application: who may sign in, and by what.

  How it works for a person is in `AppTemplateWeb.UserAuth` (which pages need one) and
  `AppTemplateWeb.AuthController` (coming in and leaving).
  """
  use Boundary, deps: [], exports: [Attempts, PasswordSize, User]
  use Ash.Domain, otp_app: :app_template

  alias AppTemplate.Accounts.{Token, User}

  alias AshAuthentication.TokenResource.Actions

  resources do
    resource Token
    resource User
  end

  @doc """
  Whether the password of the sign-in that made this token is still the password. bcrypt takes long
  enough for a change to end the sessions before this one is written; the lock waits for a change that
  is under way. A token that came too late is ended here.
  """
  def confirm_session(user, token) do
    case Ash.get(User, user.id, actor: user, lock: "FOR SHARE") do
      {:ok, %{hashed_password: hash}} when hash == user.hashed_password -> :ok
      _changed -> with :ok <- Actions.revoke(Token, token), do: :error
    end
  end

  @doc "Whether the session of this token has ended. A database that does not answer has ended nothing."
  def session_ended?(token), do: Actions.get_token(Token, %{"token" => token, "purpose" => "user"}) == {:ok, []}
end
