import Config

config :app_template, Oban, testing: :manual

config :ash,
  policies: [show_policy_breakdowns?: true],
  keyset_signing_secret: "Q2+aq90CBGntxH2H7UVHoDXgcLM/HBZIzy7iBrJHx7s",
  disable_async?: true

# Configure your database: app_template_test<DATABASE_SUFFIX><partition>. A working copy has
# its own suffix in .env (database_suffix.exs). A MIX_TEST_PARTITION of a copy comes after
# `__p`: a suffix never holds `__`, so partition 1 of the copy `fix` is not the copy `fix1`.
# The main checkout keeps app_template_test<partition>.
{database_suffix, _} = Code.eval_file("database_suffix.exs", __DIR__)
test_partition = System.get_env("MIX_TEST_PARTITION", "")

test_db_suffix =
  if database_suffix == "" or test_partition == "",
    do: database_suffix <> test_partition,
    else: "#{database_suffix}__p#{test_partition}"

# the BEAMs of bin/test-partitioned would write one list of failures over each other
if test_partition != "" do
  config :ex_unit,
    failures_manifest_path: Path.expand("../_build/test/failures__p#{test_partition}", __DIR__)
end

config :app_template, AppTemplate.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  port: String.to_integer(System.get_env("PGPORT", "5432")),
  database: "app_template_test#{test_db_suffix}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2,
  # a LiveView that reads in parallel tasks shares the test's one sandbox connection: under
  # the full suite on a loaded machine a task waited seconds and was dropped (default 50 ms),
  # while the same test passes alone. A drop here is a queue of the test's own processes, not
  # a shortage of the pool; a test that is really stuck fails on its own timeout
  queue_target: 10_000,
  queue_interval: 10_000

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :app_template, AppTemplateWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "j/hjZMVpKCQUjZcWsqycj6vEq8H7vELU92hEAwNgjhX9bCsF1JzTyj7gxbKU7goP",
  server: false

# the dev-only routes (the demo screen, the dashboards) compile in test too: their dead
# render is tested (test/app_template_web/dead_render_test.exs)
config :app_template, dev_routes: true

# LiveVue.Test.get_vue(view).props holds all props, not only the first render's: the changes the
# page gets are put together as in the browser
config :live_vue, track_client_props: true

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true
