defmodule RockskyDemo.MixProject do
  use Mix.Project
  def project, do: [app: :rocksky_demo, version: "0.1.0", elixir: "~> 1.15", deps: deps()]
  def application, do: [extra_applications: [:logger]]
  defp deps, do: [{:rocksky_ex, "~> 0.6"}]
end
