defmodule Mix.Tasks.AppTemplate.FileLength do
  @shortdoc "Names the files near the length limit of .credo.exs (Checks.FileLength)"
  @moduledoc """
  Prints the files of lib/, dev/ and test/ longer than `warn_lines` and not over
  `max_lines` of `Checks.FileLength` in `.credo.exs`, except the ones it lists with a
  reason; the client's .ts and .vue files too, whose limit is `max-lines` of
  `.oxlintrc.json` and `eslint.config.mjs`. It never fails: `mix precommit` runs it
  after credo, so the next change to such a file thinks about the split before the limit
  stops it.

      mix app_template.file_length
  """
  use Mix.Task
  # reads files and .credo.exs, calls no part of the product
  use Boundary, top_level?: true, deps: []

  @dirs ["lib", "dev", "test"]
  # the client's own code: shadcn-vue's copied primitives (components/ui) are not checked
  @assets ["assets/js", "assets/lib", "assets/vue", "assets/components"]

  @impl true
  def run(_args) do
    {max, warn, excluded} = params()

    paths =
      Enum.flat_map(@dirs, &Path.wildcard(Path.join(&1, "**/*.{ex,exs}"))) ++
        (@assets
         |> Enum.flat_map(&Path.wildcard(Path.join(&1, "**/*.{ts,vue}")))
         |> Enum.reject(&String.starts_with?(&1, "assets/components/ui/")))

    near =
      for path <- paths,
          not Map.has_key?(excluded, path),
          lines = path |> File.read!() |> :binary.matches("\n") |> length(),
          lines > warn and lines <= max do
        {lines, path}
      end

    if near != [] do
      Mix.shell().info(
        "Near the limit of #{max} lines (.credo.exs, Checks.FileLength): " <>
          "think how to split them by what each part does."
      )

      for {lines, path} <- Enum.sort(near, :desc), do: Mix.shell().info("  #{lines}  #{path}")
    end

    :ok
  end

  defp params do
    {config, _binding} = Code.eval_file(".credo.exs")

    params =
      config.configs
      |> Enum.find(&(&1.name == "default"))
      |> get_in([:checks, :extra])
      |> List.keyfind(Checks.FileLength, 0)
      |> elem(1)

    {Keyword.get(params, :max_lines, 600), Keyword.get(params, :warn_lines, 570),
     Keyword.get(params, :excluded, %{})}
  end
end
