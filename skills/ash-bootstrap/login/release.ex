  @doc """
  Gives a person a new password and prints it. Adds the person when there is none, so the first one
  gets in this way, and so does whoever forgot theirs; the sessions of before end.

      bin/app_template eval 'AppTemplate.Release.give_password("anna@example.com")'
  """
  def give_password(email) do
    load_app()
    password = Base.url_encode64(:crypto.strong_rand_bytes(12))

    {:ok, user, _started} =
      Ecto.Migrator.with_repo(AppTemplate.Repo, fn _repo -> save_password(email, password) end)

    IO.puts("email: #{user.email}\npassword: #{password}")
  end

  # nobody acts here, it is whoever runs the release: past the policies
  defp save_password(email, password) do
    case Ash.get!(AppTemplate.Accounts.User, %{email: email}, authorize?: false, error?: false) do
      nil -> Ash.create!(AppTemplate.Accounts.User, %{email: email, password: password}, action: :add, authorize?: false)
      user -> Ash.update!(user, %{password: password}, action: :set_password, authorize?: false)
    end
  end

