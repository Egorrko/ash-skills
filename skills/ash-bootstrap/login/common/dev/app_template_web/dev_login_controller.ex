defmodule AppTemplateWeb.DevLoginController do
  @moduledoc """
  `/dev/login/alice?return_to=/orders`: signed in as alice@example.com, who is made on the first
  visit with the password `dev-password`. It is in `dev/`, so a release does not have it.
  """
  use AppTemplateWeb, :controller

  import AshAuthentication.Plug.Helpers, only: [store_in_session: 2]

  alias AppTemplate.Accounts.User
  alias AppTemplateWeb.UserAuth

  def show(conn, %{"name" => name} = params) do
    email = if name =~ "@", do: name, else: name <> "@example.com"
    user = Ash.get!(User, %{email: email}, authorize?: false, error?: false) || add(email)
    {:ok, token, _claims} = AshAuthentication.Jwt.token_for_user(user)

    conn
    |> store_in_session(Ash.Resource.put_metadata(user, :token, token))
    |> redirect(to: UserAuth.return_to(params))
  end

  defp add(email) do
    User
    |> Ash.Changeset.for_create(:add, %{email: email, password: "dev-password"})
    # bin/walk comes with two browsers at once: the second takes whom the first has just made
    |> Ash.create!(
      upsert?: true,
      upsert_identity: :unique_email,
      upsert_fields: [:email],
      authorize?: false
    )
  end
end
