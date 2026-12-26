  scope "/", AppTemplateWeb do
    pipe_through [:browser, AppTemplateWeb.PasswordForm]

    auth_routes AuthController, AppTemplate.Accounts.User, path: "/auth"
    post "/sign-out", AuthController, :sign_out

    ash_authentication_live_session :signed_out, on_mount: {AppTemplateWeb.UserAuth, :signed_out} do
      live "/sign-in", SignInLive
      # [open]
      live "/register", RegisterLive
      # [/open]
    end
  end

  # what needs a person goes here: a LiveView into the session, a controller beside it
  scope "/", AppTemplateWeb do
    pipe_through [:browser, AppTemplateWeb.UserAuth]

    ash_authentication_live_session :signed_in, on_mount: {AppTemplateWeb.UserAuth, :signed_in} do
      live "/account", AccountLive
    end
  end

