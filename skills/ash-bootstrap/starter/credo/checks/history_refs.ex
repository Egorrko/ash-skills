defmodule Checks.HistoryRefs do
  @moduledoc false
  # A comment that explains itself through "slice 14", "§13" or "audit A3" sends the reader
  # to the history of the work (a plan, an audit, a review long closed), where a newcomer
  # has to dig out what was meant. A comment says why in its own words; it may name a
  # living document: an ADR, a .md file of docs/ with its section. Only prose is read:
  # comments, doc heredocs and one-line docs and descriptions; the texts a person reads at
  # run time are not comments.
  use Credo.Check,
    base_priority: :high,
    category: :readability,
    explanations: [
      check: """
      A comment, a @moduledoc, a @doc or a description does not point at the history of
      the project ("slice 14", "срез 7", "audit A3", "review Q46", a bare "§13" of the
      archived plan): say in words what the reference meant. A section sign stays after
      the living document it belongs to (`docs/architecture.md` §5, ADR 0003 §2, an
      RFC's spec §2.4).
      """
    ]

  @refs [
    ~r/\b[Ss]lices? \d/u,
    ~r/[Сс]рез\p{L}* \d/u,
    ~r/\b(audit|аудит\p{L}*) [A-H]\d/u,
    ~r/\b(review|ревью) Q\d/u,
    ~r/\b[Aa]rchitecture review\b/u
  ]
  @section ~r/§\s?[\d.]*\d[a-z]?/u
  @living ~r/(\.md|spec|ADR \d{4})$/u
  @doc_line ~r/^(@moduledoc|@doc|@shortdoc|description) "/

  @impl true
  def run(%SourceFile{} = source_file, params) do
    ctx = Context.build(source_file, params, __MODULE__)

    for {n, prev, line} <- source_file |> SourceFile.lines() |> prose(),
        trigger <- problems(prev, line) do
      format_issue(ctx,
        message:
          "#{inspect(trigger)} points at the project's history: say why in words, or name a living document.",
        trigger: trigger,
        line_no: n
      )
    end
  end

  # {line number, the prose line before it, the line}: comments and docs, not code
  defp prose(lines) do
    {acc, _heredoc?, _prev} =
      Enum.reduce(lines, {[], false, ""}, fn {n, line}, {acc, heredoc?, prev} ->
        trimmed = String.trim(line)
        quotes = line |> :binary.matches(~s(""")) |> length()

        cond do
          heredoc? and quotes > 0 ->
            {acc, false, ""}

          heredoc? ->
            {[{n, prev, trimmed} | acc], true, trimmed}

          rem(quotes, 2) == 1 ->
            {acc, true, ""}

          String.starts_with?(trimmed, "#") or Regex.match?(@doc_line, trimmed) ->
            {[{n, prev, trimmed} | acc], false, trimmed}

          true ->
            {acc, false, ""}
        end
      end)

    Enum.reverse(acc)
  end

  defp problems(prev, line) do
    refs = for re <- @refs, [found | _] <- [Regex.run(re, line)], do: found

    sections =
      for [{start, length}] <- Regex.scan(@section, line, return: :index),
          not living?(prev <> " " <> binary_part(line, 0, start)),
          do: binary_part(line, start, length)

    refs ++ sections
  end

  # what stands before a section sign: a document, perhaps after other sections of it
  defp living?(before) do
    text = Regex.replace(~r/[\s,`(]+$/u, before, "")

    if Regex.match?(~r/§\s?[\d.]*\d[a-z]?$/u, text),
      do: living?(Regex.replace(~r/§\s?[\d.]*\d[a-z]?$/u, text, "")),
      else: Regex.match?(@living, text)
  end
end
