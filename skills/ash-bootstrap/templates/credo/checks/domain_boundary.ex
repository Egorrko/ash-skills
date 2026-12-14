defmodule Checks.DomainBoundary do
  @moduledoc false
  # An Ash domain is a boundary: `use Boundary` lists the domains it may call, and
  # `mix compile` fails on any other reference and on a cycle. A domain without the
  # declaration is open to every module, so the rule only holds once each one has it.
  # Its exports are the facade (the domain module) and the modules others really use:
  # `exports: :all` would open every module behind the facade again.
  use Credo.Check,
    base_priority: :high,
    category: :design,
    explanations: [
      check: """
      Every module with `use Ash.Domain` also has
      `use Boundary, deps: [<the domains it calls>], exports: [<what others use>]`,
      never `exports: :all`: a call from outside goes to the domain module, or the
      module it needs is named in `exports`.
      """
    ]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    ctx = Context.build(source_file, params, __MODULE__)
    result = Credo.Code.prewalk(source_file, &walk/2, ctx)
    result.issues
  end

  defp walk({:defmodule, meta, [_name, [do: body]]} = ast, ctx) do
    uses = body |> statements() |> Enum.flat_map(&used/1)
    names = Enum.map(uses, &elem(&1, 0))

    cond do
      :"Ash.Domain" in names and :Boundary not in names ->
        {ast,
         issue(
           ctx,
           meta,
           "An Ash domain declares its boundary: use Boundary, deps: [...], exports: [...]."
         )}

      :"Ash.Domain" in names and Enum.any?(uses, &all_exported?/1) ->
        {ast,
         issue(
           ctx,
           meta,
           "An Ash domain exports its facade and what others use, not :all: name the modules in exports, or move the call to the domain module."
         )}

      true ->
        {ast, ctx}
    end
  end

  defp walk(ast, ctx), do: {ast, ctx}

  defp issue(ctx, meta, message),
    do: put_issue(ctx, format_issue(ctx, message: message, line_no: meta[:line]))

  defp statements({:__block__, _, list}), do: list
  defp statements(single), do: [single]

  defp used({:use, _, [{:__aliases__, _, parts} | rest]}),
    do: [{parts |> Enum.join(".") |> String.to_atom(), List.first(rest)}]

  defp used(_), do: []

  defp all_exported?({:Boundary, opts}) when is_list(opts),
    do: opts[:exports] == :all or match?({:all, _}, opts[:exports])

  defp all_exported?(_use), do: false
end
