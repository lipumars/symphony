defmodule SymphonyElixir.ImageGeneration do
  @moduledoc """
  Coordinates skill prompt packaging and image generation.
  """

  alias SymphonyElixir.ImageGeneration.SocialSatirePrompt

  @type result :: %{
          package: SocialSatirePrompt.package(),
          image: map()
        }

  @spec generate(map()) :: {:ok, result()} | {:error, String.t()}
  def generate(params) do
    with {:ok, package} <- SocialSatirePrompt.build(params),
         {:ok, image} <-
           client().generate(SocialSatirePrompt.image_prompt(package),
             aspect_ratio: package.aspect_ratio,
             color_mode: package.color_mode,
             size: size_for(package.aspect_ratio)
           ) do
      {:ok, %{package: package, image: image}}
    end
  end

  @spec size_for(String.t()) :: String.t()
  def size_for("16:9"), do: "1536x864"
  def size_for("4:5"), do: "1024x1280"
  def size_for("3:4"), do: "1024x1365"
  def size_for(_aspect_ratio), do: "1024x1024"

  defp client do
    case System.get_env("SYMPHONY_IMAGE_GENERATOR") do
      "fake" ->
        SymphonyElixir.ImageGeneration.FakeClient

      _ ->
        Application.get_env(
          :symphony_elixir,
          :image_generator_client,
          SymphonyElixir.ImageGeneration.OpenAIClient
        )
    end
  end
end
