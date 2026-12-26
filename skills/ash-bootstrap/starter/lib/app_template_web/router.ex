defmodule AppTemplateWeb.Router do
  use AppTemplateWeb, :router

  import Oban.Web.Router

  # the Content-Security-Policy is AppTemplateWeb.CSP's, with a nonce per page: sobelow looks
  # for it only in put_secure_browser_headers
  # sobelow_skip ["Config.CSP"]
  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {AppTemplateWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    # Content-Security-Policy with a nonce per page (AppTemplateWeb.CSP)
    plug AppTemplateWeb.CSP
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", AppTemplateWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Other scopes may use custom stacks.
  # scope "/api", AppTemplateWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard, Oban Web and the Vue demo in development
  if Application.compile_env(:app_template, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard",
        metrics: AppTemplateWeb.Telemetry,
        csp_nonce_assign_key: :csp_nonce

      live "/vue_demo", AppTemplateWeb.VueDemoLive
      get "/ui", AppTemplateWeb.UiController, :show
      get "/ui/pages", AppTemplateWeb.UiController, :pages
    end

    scope "/" do
      pipe_through :browser

      oban_dashboard("/oban", csp_nonce_assign_key: :csp_nonce)
    end
  end
end
