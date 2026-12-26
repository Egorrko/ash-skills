defmodule AppTemplateWeb.LoginAttackTest do
  @moduledoc "What somebody tries who wants into the account of another, or wants the owner out of it."
  use AppTemplateWeb.ConnCase, async: true

  import AshLiveVue.Test, only: [act: 3]
  import ExUnit.CaptureIO
  import Phoenix.LiveViewTest

  alias AppTemplate.Accounts.User
  alias AppTemplate.Release
  alias AppTemplateWeb.AuthController

  # the attempts are counted by email, for all the tests together
  setup do
    email = "anna#{System.unique_integer([:positive])}@example.com"
    %{email: email, password: give_password(email)}
  end

  defp give_password(email) do
    [_, password] = Regex.run(~r/password: (\S+)/, capture_io(fn -> Release.give_password(email) end))
    password
  end

  defp enter(conn, email, password, more \\ %{}) do
    form = Map.merge(%{"user" => %{"email" => email, "password" => password}}, more)
    post(conn, "/auth/user/password/sign_in", form)
  end

  defp fail(conn, email, times), do: for(_ <- 1..times//1, do: enter(conn, email, "wrong"))
  defp in?(conn), do: conn |> get("/account") |> Map.fetch!(:status) == 200

  defp from(conn, address), do: %{conn | remote_ip: address}

  defp page(conn, path, name) do
    {:ok, view, _html} = live(conn, path)
    LiveVue.Test.get_vue(view, name: name).props
  end

  defp user(email), do: Ash.get!(User, %{email: email}, authorize?: false)

  defp change(view, email, old, new),
    do: act(view, :change_password, %{id: user(email).id, currentPassword: old, password: new})

  describe "a session does not outlive its password" do
    test "a sign-in that was checking the old password while it was changed", %{conn: conn} = context do
      before = user(context.email)
      give_password(context.email)
      # bcrypt has said yes to the old one, and the token is written after the change
      {:ok, token, _claims} = AshAuthentication.Jwt.token_for_user(before)

      conn =
        %{conn | params: %{}}
        |> init_test_session(%{})
        |> Phoenix.Controller.fetch_flash()
        |> assign(:current_user, nil)
        |> AuthController.success({:password, :sign_in}, Ash.Resource.put_metadata(before, :token, token), token)

      assert redirected_to(conn) == "/sign-in"
      refute in?(conn)
      refute build_conn() |> init_test_session(%{"user_token" => token}) |> in?()
    end

    test "a change by the old password that waited for another change", context do
      before = user(context.email)
      new = give_password(context.email)
      input = %{current_password: context.password, password: "of-a-stranger"}

      assert {:error, _refused} = Ash.update(before, input, action: :change_password, actor: before)
      assert context.conn |> enter(context.email, new) |> in?()
    end

    test "a second sign-in ends the session it replaces", %{conn: conn} = context do
      first = enter(conn, context.email, context.password)
      second = enter(first, context.email, context.password)
      refute in?(first)
      assert in?(second)
    end
  end

  describe "an open page goes to the sign-in when its session ends" do
    setup %{conn: conn} = context do
      conn = enter(conn, context.email, context.password)
      {:ok, view, _html} = live(conn, "/account")
      %{conn: conn, view: view}
    end

    test "by the sign-out, and the pages of another session stay", %{conn: conn, view: view} = context do
      other = enter(build_conn(), context.email, context.password)
      {:ok, stays, _html} = live(other, "/account")
      post(conn, "/sign-out")
      assert_redirect(view, "/sign-in")
      assert render(stays)
    end

    test "by another password", %{view: view} = context do
      {:ok, other, _html} = live(context.conn, "/account")
      # what succeeds leaves the page, so its answer is the redirect
      input = %{"id" => user(context.email).id, "currentPassword" => context.password, "password" => "another-password"}
      sent = render_hook(other, "ash", %{"act" => "change_password", "input" => input, "id" => "1"})
      assert {:error, {:redirect, %{to: "/sign-in"}}} = sent
      assert_redirect(view, "/sign-in")
    end

    test "past the pages, when the page asks", %{view: view} = context do
      send(view.pid, :check_session)
      assert render(view)
      give_password(context.email)
      # the page asks by itself every 30 seconds
      send(view.pid, :check_session)
      assert_redirect(view, "/sign-in")
    end
  end

  describe "guessing" do
    test "one address has ten attempts at an account, the right password then waits too", context do
      %{conn: conn, email: email, password: password} = context
      fail(conn, email, 10)
      refused = enter(conn, String.upcase(email), password)
      refute in?(refused)
      assert page(refused, "/sign-in", "SignIn")["refused"] == "too_many"
      # the account itself is not shut
      assert conn |> from({192, 0, 2, 1}) |> enter(email, password) |> in?()
    end

    test "one address has fifty attempts at all the accounts", %{conn: conn} = context do
      for n <- 1..50, do: enter(conn, "nobody#{n}@example.com", "wrong")
      refute conn |> enter(context.email, context.password) |> in?()
    end

    test "many addresses shut a new browser out, not the one that has been in", context do
      %{conn: conn, email: email, password: password} = context
      known = conn |> enter(email, password) |> post("/sign-out")
      for n <- 1..10, do: conn |> from({192, 0, 2, n}) |> fail(email, 10)

      refute conn |> enter(email, password) |> in?()
      assert known |> enter(email, password) |> in?()
      fail(known, email, 10)
      refute known |> enter(email, password) |> in?()
    end

    test "a good sign-in does not count", %{conn: conn} = context do
      for _ <- 1..12, do: assert(conn |> enter(context.email, context.password) |> in?())
    end

    test "the current password has ten guesses", context do
      %{conn: conn, email: email, password: password} = context
      {:ok, view, _html} = conn |> enter(email, password) |> live("/account")
      for _ <- 1..10, do: assert(%{field: "currentPassword"} = change(view, email, "wrong", "another-password"))
      assert %{ok: false, code: "too_many"} = change(view, email, password, "another-password")
    end

    test "the address is that of the connection, whatever the request says", context do
      %{conn: conn, email: email, password: password} = context
      fail(conn, email, 10)
      said = put_req_header(conn, "x-forwarded-for", "203.0.113.7")
      log = ExUnit.CaptureLog.capture_log(fn -> refute said |> enter(email, password) |> in?() end)
      assert log =~ "PROXY_HOPS"
    end
  end

  test "the log hides both passwords of a change" do
    input = %{"input" => %{"currentPassword" => "secret-1", "password" => "secret-2"}}
    refute inspect(Phoenix.Logger.filter_values(input)) =~ "secret-"
  end

  test "a password that bcrypt would cut is refused", %{conn: conn} = context do
    {:ok, view, _html} = conn |> enter(context.email, context.password) |> live("/account")

    for long <- [String.duplicate("a", 73), String.duplicate("я", 37), "a\0bcdefghij"] do
      assert %{ok: false, field: "password"} = change(view, context.email, context.password, long)
    end

    # and what follows the 72 bytes is not dropped in silence at the sign-in either
    whole = String.duplicate("a", 72)
    context.email |> user() |> Ash.update!(%{password: whole}, action: :set_password, authorize?: false)
    refute conn |> enter(context.email, whole <> "more") |> in?()
    assert conn |> enter(context.email, whole) |> in?()
  end

  test "what no page sends is refused, not a failure of the server", %{conn: conn} = context do
    sign_in = "/auth/user/password/sign_in"
    assert conn |> post(sign_in, %{"user" => "x"}) |> redirected_to() == "/sign-in"
    assert conn |> post(sign_in, %{"user" => %{"email" => %{"a" => "b"}, "password" => "x"}}) |> redirected_to() == "/sign-in"
    assert conn |> enter(String.duplicate("a", 5000) <> "@example.com", "wrong") |> redirected_to() == "/sign-in"
    assert conn |> enter("a\0@example.com", "wrong") |> redirected_to() == "/sign-in"
    back = enter(conn, context.email, context.password, %{"return_to" => "/a\\b"})
    assert redirected_to(back) == "/"
  end

  test "an email is what a browser sends: no invisible letter, no letter that looks like another" do
    for email <- ["ne\u200Bw@example.com", "n\u0435w@example.com", "n\u3164w@example.com"] do
      input = %{email: email, password: "a-password"}
      assert {:error, _refused} = Ash.create(User, input, action: :add, authorize?: false)
    end
  end

  test "the screen of the account takes anything", %{conn: conn} do
    conn = sign_in(conn, "fuzz")
    AshLiveVue.Fuzz.check!(fn -> live(conn, "/account") end)
  end
  # [open]

  test "one address registers thirty accounts", %{conn: conn} do
    register = fn n ->
      user = %{"email" => "new#{n}@example.com", "password" => "a-password", "password_confirmation" => "a-password"}
      post(conn, "/auth/user/password/register", %{"user" => user})
    end

    for n <- 1..30, do: assert(n |> register.() |> in?())
    refused = register.(31)
    refute in?(refused)
    assert page(refused, "/register", "Register")["refused"] == "too_many"
  end
  # [/open]
end
