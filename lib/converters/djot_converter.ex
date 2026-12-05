defmodule Pdx.Converters.DjotConverter do
  @moduledoc "Djot converter backed by `Markup.Djot` (jotdown)."

  use Pdx.Converter, key: :pdx_djot

  @smart %{
    left_single_quote: "‘",
    right_single_quote: "’",
    left_double_quote: "“",
    right_double_quote: "”",
    ellipsis: "…",
    en_dash: "–",
    em_dash: "—"
  }

  @impl Pdx.Converter
  def new(source, options) do
    [source: source, language: :djot]
    |> Kernel.++(options)
    |> Markup.new()
    |> Markup.Document.append_steps(plaintext_code_blocks: &plaintext_code_blocks/1)
  end

  # Markup.Djot skips language "" blocks; Autumn used to highlight them as plaintext
  # (pre.athl), so keep them styled. A predicate, not a struct selector: struct selectors
  # treat default-valued fields as wildcards and would match every code block.
  defp plaintext_code_blocks(doc) do
    Markup.Document.update_nodes(
      doc,
      &match?(%Markup.Djot.CodeBlock{language: ""}, &1),
      &%{&1 | language: "plaintext"}
    )
  end

  @impl Pdx.Converter
  def text_fragment(%Markup.Djot.Text{literal: literal}), do: literal
  def text_fragment(%Markup.Djot.Verbatim{literal: literal}), do: literal
  def text_fragment(%Markup.Djot.SmartPunctuation{kind: kind}), do: Map.fetch!(@smart, kind)
  def text_fragment(%Markup.Djot.NonBreakingSpace{}), do: "\u00A0"
  def text_fragment(%Markup.Djot.SoftBreak{}), do: " "
  def text_fragment(%Markup.Djot.HardBreak{}), do: " "
  def text_fragment(%Markup.Djot.Symbol{name: name}), do: ":#{name}:"
  def text_fragment(_node), do: ""

  @impl Pdx.Converter
  def heading_id(%Markup.Djot.Heading{id: id}, _text, seen), do: {id, seen}
end
