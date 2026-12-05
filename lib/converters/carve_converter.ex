defmodule Pdx.Converters.CarveConverter do
  @moduledoc "Carve converter backed by `Markup.Carve` (carve-rs 0.2)."

  use Pdx.Converter, key: :pdx_carve

  @impl Pdx.Converter
  def new(source, options) do
    [source: source, language: :carve]
    |> Kernel.++(options)
    |> Markup.new()
    |> Markup.Document.append_steps(plaintext_code_blocks: &plaintext_code_blocks/1)
  end

  # Markup.Carve's highlighter skips blocks without a syntax; highlight them as plaintext so
  # bare fences are styled like the Djot ones. A predicate, not a struct selector: struct
  # selectors treat default-valued fields as wildcards and would match every code block.
  defp plaintext_code_blocks(doc) do
    Markup.Document.update_nodes(
      doc,
      &match?(%Markup.Carve.CodeBlock{syntax: syntax} when syntax in [nil, ""], &1),
      &%{&1 | syntax: "plaintext"}
    )
  end

  @impl Pdx.Converter
  def text_fragment(%Markup.Carve.Text{literal: literal}), do: literal
  def text_fragment(%Markup.Carve.Code{literal: literal}), do: literal
  def text_fragment(%Markup.Carve.SmartPunctuation{glyph: glyph}), do: glyph
  def text_fragment(%Markup.Carve.NonBreakingSpace{}), do: "\u00A0"
  def text_fragment(%Markup.Carve.SoftBreak{}), do: " "
  def text_fragment(%Markup.Carve.HardBreak{}), do: " "
  def text_fragment(%Markup.Carve.Symbol{name: name}), do: ":#{name}:"
  def text_fragment(_node), do: ""

  # carve-rs assigns (and de-duplicates) heading ids at parse time; an authored id wins.
  @impl Pdx.Converter
  def heading_id(%Markup.Carve.Heading{attrs: attrs, generated_id: generated}, _text, seen),
    do: {Markup.Carve.Attributes.get(attrs, "id") || generated, seen}

  # carve-rs models a figure as a `role: "image"` paragraph whose caption holds paragraphs of
  # its own; neither is body prose (Carvex had a separate `Figure` node).
  @impl Pdx.Converter
  def body_paragraphs(doc) do
    doc
    |> Markup.Document.update_nodes(
      &match?(%{caption: %Markup.Carve.Caption{}}, &1),
      &%{&1 | caption: nil}
    )
    |> Access.get(:paragraph)
    |> List.wrap()
    |> Enum.reject(&match?(%Markup.Carve.Paragraph{role: "image"}, &1))
  end
end
