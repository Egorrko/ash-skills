defmodule AppTemplate.Accounts.Token do
  @moduledoc """
  The sessions: a session holds a token, and one that is not in this table opens nothing. So after a
  sign-out or a changed password no request passes, whatever cookie the browser keeps. A page that is
  open already is sent away by `AppTemplateWeb.UserAuth`: at once, or within 30 seconds when the
  session was ended past the pages (`AppTemplate.Release.give_password/1`).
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
