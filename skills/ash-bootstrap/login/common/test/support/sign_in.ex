defmodule AppTemplateWeb.SignIn do
  @moduledoc """
  A test of a page behind the sign-in: `conn |> sign_in("anna") |> get(~p"/account")`.
  """
  import Phoenix.ConnTest

  @endpoint AppTemplateWeb.Endpoint

  @doc "The conn with the session of a person, made when there is none, by the dev login that bin/walk uses."
  def sign_in(conn, name), do: conn |> get("/dev/login/#{name}") |> recycle()
end
