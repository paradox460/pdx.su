defmodule Pdx.Converter do
  @moduledoc """
  Conversion pipeline shared by the Markdown, Djot, and Carve converters, all backed by
  `Markup`. Every language parses to a `Markup.Document`, so running steps, rendering, and
  the image rewrite are generic. Each converter implements the callbacks below for the
  language-specific parts.
  """

  alias Markup.Document

  @type toc_entry :: %{text: String.t(), id: String.t(), depth: 2..4}

  @callback new(source :: String.t(), options :: keyword()) :: Document.t()
  @callback text_fragment(node :: struct()) :: String.t()
  @callback heading_id(
              heading :: struct(),
              text :: String.t(),
              seen :: %{String.t() => pos_integer()}
            ) :: {String.t(), %{String.t() => pos_integer()}}
  @doc "Prose paragraphs of `doc` in document order, excluding figures and captions."
  @callback body_paragraphs(doc :: Document.t()) :: [struct()]

  defmacro __using__(opts) do
    quote do
      use Tableau.Extension, key: unquote(opts[:key])
      @behaviour Pdx.Converter

      @impl Tableau.Extension
      def convert(body), do: Pdx.Converter.convert(__MODULE__, body)

      @impl Pdx.Converter
      def body_paragraphs(doc), do: List.wrap(doc[:paragraph])

      defoverridable body_paragraphs: 1
    end
  end

  @doc "Parses `source` with `engine`'s language, applies the common steps, and runs the pipeline."
  @spec document(module(), String.t()) :: Document.t()
  def document(engine, source) do
    source
    |> engine.new(Application.get_env(:tableau, engine, []))
    |> maybe_netlify_images()
    |> run()
  end

  @doc "Converts `source` to HTML with `engine`."
  @spec convert(module(), String.t()) :: String.t()
  def convert(engine, source), do: engine |> document(source) |> Markup.to_html!()

  @doc "Plain text of `node` and its descendants."
  @spec text(module(), struct()) :: String.t()
  def text(engine, node), do: Enum.map_join(node, &engine.text_fragment/1)

  @doc """
  Table of contents for h2–h4 headings. Every heading feeds the id de-duplication, so ids
  match the ones the engine renders.
  """
  @spec toc(module(), Document.t()) :: [toc_entry()]
  def toc(engine, doc) do
    doc[:heading]
    |> List.wrap()
    |> Enum.flat_map_reduce(%{}, fn heading, seen ->
      text = text(engine, heading)
      {id, seen} = engine.heading_id(heading, text, seen)

      if heading.level in 2..4 and text != "" do
        {[%{text: text, id: id, depth: heading.level}], seen}
      else
        {[], seen}
      end
    end)
    |> elem(0)
  end

  @doc "The converter configured for the post's file extension, or `nil`."
  @spec engine_for(map()) :: module() | nil
  def engine_for(post), do: Application.get_env(:tableau, :config)[:converters][post.ext]

  defp maybe_netlify_images(doc) do
    if Application.get_env(:pdx, :netlify, false),
      do: Document.append_steps(doc, netlify_images: &netlify_images/1),
      else: doc
  end

  defp netlify_images(doc) do
    Document.update_nodes(doc, :image, fn
      %{url: "/postimages/" <> _ = url} = image -> %{image | url: "/.netlify/images?url=" <> url}
      image -> image
    end)
  end

  defp run(doc) do
    case Document.run(doc) do
      {_doc, exception} -> raise exception
      doc -> doc
    end
  end
end
