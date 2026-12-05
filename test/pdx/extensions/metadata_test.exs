defmodule Pdx.Extensions.MetadataTest do
  use ExUnit.Case, async: true

  alias Pdx.Converters.{CarveConverter, MarkdownConverter}

  defp description(markdown) do
    post = %{
      engine: MarkdownConverter,
      document: Pdx.Converter.document(MarkdownConverter, markdown)
    }

    {:ok, %{posts: [%{metadata: %{description: description}}]}} =
      Pdx.Extensions.Metadata.pre_build(%{posts: [post]})

    description
  end

  test "keeps a short paragraph intact, without an ellipsis" do
    assert description("Just one sentence.\n") == "Just one sentence."
    assert description("One. Two!\n") == "One. Two!"
  end

  test "truncates after two sentences and marks the cut" do
    assert description("One. Two. Three.\n") == "One. Two…"
  end

  test "does not split on abbreviations or decimals" do
    assert description("Use e.g. version 1.5 here. Then more. And more.\n") ==
             "Use e.g. version 1.5 here. Then more…"
  end

  test "Carve image uses url" do
    post = %{
      engine: CarveConverter,
      document: Pdx.Converter.document(CarveConverter, "![a](/postimages/a.png)\n")
    }

    {:ok, %{posts: [%{metadata: metadata}]}} = Pdx.Extensions.Metadata.pre_build(%{posts: [post]})
    assert metadata.image == "https://pdx.su/postimages/a.png"
  end

  test "Carve description skips a leading captioned figure" do
    source = "![a](/postimages/a.png)\n^ The caption\n\nBody text.\n"
    post = %{engine: CarveConverter, document: Pdx.Converter.document(CarveConverter, source)}

    {:ok, %{posts: [%{metadata: metadata}]}} = Pdx.Extensions.Metadata.pre_build(%{posts: [post]})
    assert metadata.description == "Body text."
  end
end
