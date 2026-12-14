defmodule AppTemplate.EnvExampleTest do
  @moduledoc """
  .env.example names every variable config/runtime.exs reads, and nothing else: an operator
  learns the settings of a release from that one file.
  """
  use ExUnit.Case, async: true

  # read by config/database_suffix.exs from the .env of a working copy, not by the release
  @dev_only ~w(DATABASE_SUFFIX)

  # a quoted upper-case name on a line of code, not a comment: System.get_env("X") and the
  # names in lists runtime.exs walks
  defp read_by_runtime do
    "config/runtime.exs"
    |> File.read!()
    |> String.split("\n")
    |> Enum.reject(&String.starts_with?(String.trim_leading(&1), "#"))
    |> Enum.flat_map(&Regex.scan(~r/"([A-Z][A-Z0-9_]+)"/, &1, capture: :all_but_first))
    |> List.flatten()
    |> MapSet.new()
  end

  # NAME=value, commented out or not
  defp listed do
    ~r/^#?[ \t]*([A-Z][A-Z0-9_]+)=/m
    |> Regex.scan(File.read!(".env.example"), capture: :all_but_first)
    |> List.flatten()
    |> MapSet.new()
    |> MapSet.difference(MapSet.new(@dev_only))
  end

  test "every variable config/runtime.exs reads is in .env.example" do
    assert read_by_runtime() |> MapSet.difference(listed()) |> Enum.sort() == []
  end

  test ".env.example names no variable config/runtime.exs does not read" do
    assert listed() |> MapSet.difference(read_by_runtime()) |> Enum.sort() == []
  end
end
