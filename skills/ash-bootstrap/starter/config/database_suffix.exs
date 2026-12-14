# The suffix of the dev and test databases of a working copy (rift, git worktree): a line
# `DATABASE_SUFFIX=_rift_<copy>` in the copy's .env, and the copy lives on its own
# `app_template_dev_rift_<copy>` and `app_template_test_rift_<copy>`. No such line (the main
# checkout) — an empty suffix, the shared databases. Prod reads DATABASE_URL.
#
# Read from the file, not the environment: `mix test`, `mix ash.migrate` and `mix ash.codegen`
# in a copy do not load .env, and a variable inherited from a neighbour's terminal would lead
# to someone else's database.
#
#     {database_suffix, _} = Code.eval_file("database_suffix.exs", __DIR__)
case File.read(Path.expand("../.env", __DIR__)) do
  {:ok, env} ->
    case Regex.scan(~r/^DATABASE_SUFFIX=([a-z0-9_]*)[ \t]*$/m, env, capture: :all_but_first) do
      [] -> ""
      found -> found |> List.last() |> hd()
    end

  {:error, _} ->
    ""
end
