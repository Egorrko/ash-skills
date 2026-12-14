defmodule AppTemplate.Eventually do
  @moduledoc """
  Waits in a test for what another process does (a job's result, a LiveView's next props, a
  row a task writes): one loop instead of a copy in each test file, and never a
  `Process.sleep` for a guessed window. `AppTemplate.DataCase` and `AppTemplateWeb.ConnCase`
  import it.
  """

  import ExUnit.Assertions, only: [flunk: 1]

  @doc """
  Calls `fun` every `:interval` ms (30) until it returns a truthy value, and returns that
  value. After `:timeout` ms (5 000) the test fails with `:message`; with `flunk: false`
  the last value (`nil` or `false`) comes back instead.
  """
  @spec eventually((-> term()), keyword()) :: term()
  def eventually(fun, opts \\ []) do
    deadline = System.monotonic_time(:millisecond) + Keyword.get(opts, :timeout, 5_000)
    loop(fun, deadline, opts)
  end

  defp loop(fun, deadline, opts) do
    case fun.() do
      falsy when falsy in [nil, false] ->
        if System.monotonic_time(:millisecond) < deadline do
          Process.sleep(Keyword.get(opts, :interval, 30))
          loop(fun, deadline, opts)
        else
          give_up(falsy, opts)
        end

      value ->
        value
    end
  end

  defp give_up(last, opts) do
    if Keyword.get(opts, :flunk, true),
      do:
        flunk(
          "#{Keyword.get(opts, :message, "not reached")} in #{Keyword.get(opts, :timeout, 5_000)} ms"
        ),
      else: last
  end
end
