defmodule AppTemplate.Accounts.Attempts do
  @moduledoc """
  Counts attempts in windows of 15 minutes. The counters are in the memory of one node: a restart
  forgets them, and with several nodes each counts its own.
  """
  use GenServer

  @window to_timeout(minute: 15)

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @doc """
  Counts one more attempt under each key of `[{key, limit}]`; false at the first that is over its limit,
  and the keys after it are not counted. It counts before the attempt: many at once do not slip through.
  """
  def take(limits) do
    Enum.all?(limits, fn {key, limit} -> count(key, 1) <= limit end)
  end

  @doc "The attempt was a good one: it does not count."
  def give_back(limits), do: Enum.each(limits, fn {key, _limit} -> count(key, -1) end)

  defp count(key, n) do
    key = {window(), key}
    :ets.update_counter(__MODULE__, key, n, {key, 0})
  end

  defp window, do: div(System.system_time(:millisecond), @window)

  @impl true
  def init(nil) do
    :ets.new(__MODULE__, [:named_table, :public, write_concurrency: true])
    :timer.send_interval(@window, :forget)
    {:ok, nil}
  end

  @impl true
  def handle_info(:forget, state) do
    :ets.select_delete(__MODULE__, [{{{:"$1", :_}, :_}, [{:<, :"$1", window()}], [true]}])
    {:noreply, state}
  end
end
