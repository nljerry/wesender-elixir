defmodule Wesender.MixProject do
  use Mix.Project

  def project do
    [
      app:         :wesender,
      version:     "1.0.0",
      elixir:      "~> 1.14",
      description: "Officiële Elixir SDK voor de WeSender e-mail API",
      package:     package(),
      deps:        deps(),
      docs:        [main: "Wesender"],
      source_url:  "https://github.com/wesender/wesender-elixir",
    ]
  end

  def application, do: [extra_applications: [:logger]]

  defp deps do
    [
      {:req,     "~> 0.5"},
      {:ex_doc,  "~> 0.31", only: :dev, runtime: false},
    ]
  end

  defp package do
    [
      name:        "wesender",
      licenses:    ["MIT"],
      links:       %{"GitHub" => "https://github.com/wesender/wesender-elixir",
                     "Docs"   => "https://wesender.nl/docs/sdks/elixir"},
      maintainers: ["WeSender"],
    ]
  end
end
