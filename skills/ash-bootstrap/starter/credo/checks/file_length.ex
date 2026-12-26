defmodule Checks.FileLength do
  @moduledoc false
  # An agent edits a long file by fragments and misses what it already contains, so
  # the same thing gets written twice. The limit keeps every file readable whole.
  # `mix app_template.file_length` (in `mix precommit`) prints the files near the limit.
  use Credo.Check,
    base_priority: :high,
    category: :design,
    param_defaults: [max_lines: 600, warn_lines: 570, excluded: %{}],
    explanations: [
      check: """
      A file longer than :max_lines is split by responsibility: an Ash resource's
      changes, validations and calculations go to their own modules or fragments, a
      LiveView's event groups to components or helper modules. Squeezing the code to fit
      is not a split. A file that is one responsibility and cannot be split goes into
      :excluded with the reason; an exception whose file is gone or no longer longer than
      :warn_lines is an issue itself, so the list does not rot.
      """,
      params: [
        max_lines: "The longest file allowed, in lines.",
        warn_lines: "From here on `mix app_template.file_length` names the file; below it an exception is stale.",
        excluded: "Files the limit does not hold, path => the reason."
      ]
    ]

  @config ".credo.exs"

  @impl true
  def run_on_all_source_files(exec, source_files, params) do
    max = Params.get(params, :max_lines, __MODULE__)
    warn = Params.get(params, :warn_lines, __MODULE__)
    excluded = Params.get(params, :excluded, __MODULE__)

    long =
      for source_file <- source_files,
          not Map.has_key?(excluded, Path.relative_to_cwd(source_file.filename)),
          lines = count(SourceFile.source(source_file)),
          lines > max do
        ctx = Context.build(source_file, params, __MODULE__)

        format_issue(ctx,
          message:
            "#{lines} lines, the limit is #{max}: split it by responsibility, or list it in excluded: of " <>
              ".credo.exs with the reason. Squeezing the code to fit is not a split.",
          line_no: 1
        )
      end

    append_issues_and_timings(long ++ stale(excluded, warn, params), exec)
    :ok
  end

  @doc false
  # lines as `wc -l` counts them
  def count(text), do: text |> :binary.matches("\n") |> length()

  # an exception for a file that is gone or short enough is reported on .credo.exs
  defp stale(excluded, _warn, _params) when map_size(excluded) == 0, do: []

  defp stale(excluded, warn, params) do
    config = SourceFile.parse(File.read!(@config), @config)
    ctx = Context.build(config, params, __MODULE__)

    for {path, _reason} <- Enum.sort(excluded),
        problem = problem(path, warn) do
      format_issue(ctx,
        message: "the exception for #{path}: #{problem}; take it off the list.",
        trigger: path,
        line_no: line_of(config, path)
      )
    end
  end

  defp problem(path, warn) do
    case File.read(path) do
      {:ok, text} ->
        lines = count(text)
        if lines <= warn, do: "#{lines} lines, not near the limit any more"

      {:error, _} ->
        "no such file"
    end
  end

  defp line_of(config, path) do
    config
    |> SourceFile.lines()
    |> Enum.find_value(1, fn {n, line} -> String.contains?(line, inspect(path)) && n end)
  end
end
