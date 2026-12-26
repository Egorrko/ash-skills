defmodule AppTemplateWeb.LoginTest do
  @moduledoc "Coming in, leaving, and what a stranger does not get."
  use AppTemplateWeb.ConnCase, async: true

  import AshLiveVue.Test, only: [act: 3]
  import ExUnit.CaptureIO
  import Phoenix.LiveViewTest

  alias AppTemplate.Accounts.User
  alias AppTemplate.Release

  @email "anna@example.com"

  setup do
    [_, password] = Regex.run(~r/password: (\S+)/, capture_io(fn -> Release.give_password(@email) end))
    %{password: password}
  end

  defp enter(conn, password, more \\ %{}) do
    form = Map.merge(%{"user" => %{"email" => @email, "password" => password}}, more)
    post(conn, "/auth/user/password/sign_in", form)
  end

  defp props(conn, path, name) do
    {:ok, view, _html} = live(conn, path)
    LiveVue.Test.get_vue(view, name: name).props
  end

  test "a stranger is sent to the sign-in and then where they were going", %{conn: conn} = context do
    assert redirected_to(get(conn, "/account?a=1")) == "/sign-in?return_to=%2Faccount%3Fa%3D1"
    assert props(conn, "/sign-in?return_to=/account", "SignIn")["back"] == "/account"

    conn = enter(conn, context.password, %{"return_to" => "/account"})
    assert redirected_to(conn) == "/account"
    assert props(conn, "/account", "Account")["user"]["email"] == @email
    # who is in already has nothing to do there
    assert redirected_to(get(conn, "/sign-in")) == "/"
  end

  test "a wrong password and an unknown email get the same answer", %{conn: conn} do
    for email <- [@email, "nobody@example.com"] do
      conn = enter(conn, "wrong", %{"user" => %{"email" => email, "password" => "wrong"}})
      assert redirected_to(conn) == "/sign-in"
      assert %{"refused" => "password", "email" => ^email} = props(conn, "/sign-in", "SignIn")
      assert redirected_to(get(conn, "/account")) =~ "/sign-in"
    end
  end

  test "after the sign-in nobody is sent to another site", %{conn: conn, password: password} do
    for path <- ["//evil.example", "/\\evil.example", "https://evil.example", "/\t/evil.example"] do
      assert redirected_to(enter(conn, password, %{"return_to" => path})) == "/"
    end
  end

  test "the sign-out ends the session itself, not only the cookie", %{conn: conn} do
    conn = sign_in(conn, "bob")
    assert html_response(get(conn, "/account"), 200)
    assert redirected_to(post(conn, "/sign-out")) == "/sign-in"
    # the cookie from before the sign-out
    assert redirected_to(get(conn, "/account")) =~ "/sign-in"
  end

  test "a changed password ends every session and is the one that works", context do
    %{conn: conn, password: old} = context
    conn = enter(conn, old)
    {:ok, view, _html} = live(conn, "/account")
    id = LiveVue.Test.get_vue(view, name: "Account").props["user"]["id"]
    change = &act(view, :change_password, %{id: id, currentPassword: &1, password: &2})

    assert %{ok: false, field: "currentPassword"} = change.("wrong", "another-password")
    assert %{ok: false, field: "password"} = change.(old, "short")
    # what succeeds leaves the page, so its answer is the redirect
    input = %{"id" => id, "currentPassword" => old, "password" => "another-password"}
    sent = render_hook(view, "ash", %{"act" => "change_password", "input" => input, "id" => "1"})
    assert {:error, {:redirect, %{to: "/sign-in"}}} = sent

    assert redirected_to(get(conn, "/account")) =~ "/sign-in"
    assert redirected_to(enter(build_conn(), old)) == "/sign-in"
    assert redirected_to(enter(build_conn(), "another-password")) == "/"
  end

  test "give_password gives a new password to the person who is there", %{conn: conn} = context do
    conn = enter(conn, context.password)
    assert capture_io(fn -> Release.give_password(@email) end) =~ "password: "
    assert [_one] = Ash.read!(User, authorize?: false)
    assert redirected_to(get(conn, "/account")) =~ "/sign-in"
  end

  test "a person sees and changes only their own record", %{conn: conn} do
    sign_in(conn, "bob")
    [anna, bob] = User |> Ash.Query.sort(:email) |> Ash.read!(authorize?: false)
    assert [%{id: id}] = Ash.read!(User, actor: bob)
    assert id == bob.id
    assert Ash.read!(User, actor: nil) == []

    for {action, input} <- [
          change_password: %{current_password: "dev-password", password: "another-password"},
          set_password: %{password: "another-password"}
        ] do
      refute Ash.can?({anna, action, input}, bob)
    end

    refute Ash.can?({User, :add, %{email: "c@example.com", password: "dev-password"}}, bob)
  end
  # [open]

  test "a person registers and is in", %{conn: conn} do
    conn = register(conn, "new@example.com", "a-password", "a-password")
    assert redirected_to(conn) == "/"
    assert props(conn, "/account", "Account")["user"]["email"] == "new@example.com"
  end

  test "a refused registration names the field", %{conn: conn} do
    for {email, password, again, field} <- [
          {@email, "a-password", "a-password", "taken"},
          {"анна@example.com", "a-password", "a-password", "email"},
          {"new@example.com", String.duplicate("я", 37), String.duplicate("я", 37), "password"},
          {"new@example.com", "short", "short", "password"},
          {"new@example.com", "a-password", "b-password", "password_confirmation"}
        ] do
      conn = register(conn, email, password, again)
      assert redirected_to(conn) == "/register"
      assert %{"refused" => ^field, "email" => ^email} = props(conn, "/register", "Register")
    end
  end

  defp register(conn, email, password, again) do
    user = %{"email" => email, "password" => password, "password_confirmation" => again}
    post(conn, "/auth/user/password/register", %{"user" => user})
  end
  # [/open]
  # [closed]

  test "nobody registers: no page, and the address of the form answers 404", %{conn: conn} do
    user = %{
      "email" => "new@example.com",
      "password" => "a-password",
      "password_confirmation" => "a-password"
    }

    assert conn |> post("/auth/user/password/register", %{"user" => user}) |> json_response(404)
    assert conn |> get("/register") |> html_response(404)
    assert [_anna] = Ash.read!(User, authorize?: false)
  end
  # [/closed]

  test "nobody signs in with Apple while mix.exs ignores the advisory of assent" do
    for user <- AshAuthentication.authenticated_resources(:app_template),
        strategy <- AshAuthentication.Info.authentication_strategies(user) do
      refute Map.get(strategy, :assent_strategy) == Assent.Strategy.Apple,
             "CVE-2026-117656 reaches Sign in with Apple. Take it out of ignore_advisories in " <>
               "mix.exs and wait for an ash_authentication that allows assent 0.3.2"
    end
  end
end
