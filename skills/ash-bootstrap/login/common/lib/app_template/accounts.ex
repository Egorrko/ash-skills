defmodule AppTemplate.Accounts do
  @moduledoc """
  The people of the application: who may sign in, and by what.

  How it works for a person is in `AppTemplateWeb.UserAuth` (which pages need one) and
  `AppTemplateWeb.AuthController` (coming in and leaving).
  """
  use Boundary, deps: [], exports: [User]
  use Ash.Domain, otp_app: :app_template

  resources do
    resource AppTemplate.Accounts.Token
    resource AppTemplate.Accounts.User
  end
end
