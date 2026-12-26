defmodule AppTemplate.Accounts.Secrets do
  @moduledoc """
  The key that signs the tokens, made from `secret_key_base`: a release has one secret to keep, and
  a new one ends every session, as it does with the cookies.
  """
  use AshAuthentication.Secret

  @impl true
  def secret_for([:authentication, :tokens, :signing_secret], _user, _opts, _context) do
    base = Application.fetch_env!(:app_template, AppTemplateWeb.Endpoint)[:secret_key_base]
    {:ok, Base.encode64(:crypto.mac(:hmac, :sha256, base, "sign-in tokens"))}
  end
end
