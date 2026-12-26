defmodule AppTemplate.Accounts.Token do
  @moduledoc """
  The sessions: a session holds a token, and one that is not in this table opens nothing. So a
  sign-out or a changed password ends a session at once, whatever cookie the browser keeps.
  """
  use Ash.Resource,
    otp_app: :app_template,
    domain: AppTemplate.Accounts,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshAuthentication.TokenResource]

  postgres do
    table "tokens"
    repo AppTemplate.Repo
  end

  actions do
    # ending all the sessions of a person reads them through the primary read
    defaults [:read]
  end

  policies do
    # its actions and attributes are those of the library, and only the library calls them
    bypass AshAuthentication.Checks.AshAuthenticationInteraction do
      authorize_if always()
    end
  end
end
