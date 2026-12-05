defmodule Pdx.MixProject do
  use Mix.Project

  def project do
    [
      app: :pdx,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:date_time_parser, "~> 1.3"},
      {:lumis, "~> 0.10"},
      {:lumis_wasm_bash, "~> 0.26"},
      {:lumis_wasm_comment, "~> 0.26"},
      {:lumis_wasm_css, "~> 0.26"},
      {:lumis_wasm_elixir, "~> 0.26"},
      {:lumis_wasm_fish, "~> 0.26"},
      {:lumis_wasm_heex, "~> 0.26"},
      {:lumis_wasm_html, "~> 0.26"},
      {:lumis_wasm_ini, "~> 0.26"},
      {:lumis_wasm_javascript, "~> 0.26"},
      {:lumis_wasm_json, "~> 0.26"},
      {:lumis_wasm_regex, "~> 0.26"},
      {:lumis_wasm_typescript, "~> 0.26"},
      {:lumis_wasm_vue, "~> 0.26"},
      {:lumis_wasm_yaml, "~> 0.26"},
      {:markup, "~> 0.1"},
      {:markup_carve, "~> 0.1"},
      {:markup_djot, "~> 0.1"},
      {:markup_markdown, "~> 0.1"},
      {:phoenix_live_view, "~> 1.2"},
      {:tableau, "~> 0.31"},
      {:tableau_dev_server, "~> 0.1", only: :dev}
    ]
  end
end
