defmodule Checks.AuthorizeFalse do
  @moduledoc false
  # The screens and the domains act for a person: they call with the actor, so the
  # policies decide what a person sees and changes, the same on every entry point.
  # `authorize?: false` reads or writes past the policies. .credo.exs lists the files
  # allowed to (a system job, a policy check, a validation inside an allowed action), each
  # with the reason.
  use Credo.Check,
    base_priority: :high,
    category: :design,
    explanations: [
      check: """
      In the domains and the screens a call goes with the actor, so the policies decide.
      `authorize?: false` skips them: what it reads or writes is no longer what the person
      may. Pass the actor, or list the file in this check's `excluded` in `.credo.exs`
      with the reason.
      """
    ]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    ctx = Context.build(source_file, params, __MODULE__)
    result = Credo.Code.prewalk(source_file, &walk/2, ctx)
    result.issues
  end

  # a call (or a match) whose own arguments hold a keyword list with authorize?: false
  defp walk({_fun, meta, args} = ast, ctx) when is_list(args) do
    if Enum.any?(args, &unauthorized?/1),
      do: {ast, put_issue(ctx, issue_for(ctx, meta))},
      else: {ast, ctx}
  end

  defp walk(ast, ctx), do: {ast, ctx}

  defp unauthorized?(list) when is_list(list),
    do: Enum.any?(list, &match?({:authorize?, false}, &1))

  defp unauthorized?(_arg), do: false

  defp issue_for(ctx, meta) do
    format_issue(ctx,
      message:
        "authorize?: false acts past the policies where the code acts for a person: pass the actor, or list this file in .credo.exs with the reason.",
      trigger: "authorize?",
      line_no: meta[:line]
    )
  end
end
