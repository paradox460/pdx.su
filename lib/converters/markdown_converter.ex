defmodule Pdx.Converters.MarkdownConverter do
  @moduledoc "Markdown converter backed by `Markup.Markdown` (comrak)."

  use Pdx.Converter, key: :pdx_markdown

  @impl Pdx.Converter
  def new(source, options), do: Markup.new([source: source, language: :markdown] ++ options)

  @impl Pdx.Converter
  def text_fragment(%Markup.Markdown.Text{literal: literal}), do: literal
  def text_fragment(%Markup.Markdown.Code{literal: literal}), do: literal
  def text_fragment(%Markup.Markdown.SoftBreak{}), do: " "
  def text_fragment(%Markup.Markdown.LineBreak{}), do: " "
  def text_fragment(_node), do: ""

  # Mirrors comrak's header id de-duplication: the first occurrence keeps the bare id,
  # later ones get `-1`, `-2`, ...
  @impl Pdx.Converter
  def heading_id(_heading, text, seen) do
    id = MDExNative.Comrak.anchorize(text)

    case Map.get(seen, id, 0) do
      0 -> {id, Map.put(seen, id, 1)}
      n -> {"#{id}-#{n}", Map.put(seen, id, n + 1)}
    end
  end
end
