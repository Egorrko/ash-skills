LiveVueContract.Coverage.start()
# a message or an async result a test waits for comes within 2 s, not ExUnit's 100 ms: on a
# loaded machine (parallel sessions, a full run) a message, a LiveView's start_async and a
# sandbox connection come later and fail tests that pass alone; render_async takes the same
# default
ExUnit.start(assert_receive_timeout: 2_000)
Ecto.Adapters.SQL.Sandbox.mode(AppTemplate.Repo, :manual)
