defmodule SymphonyElixir.ImageGeneration.FakeClient do
  @moduledoc """
  Deterministic image client for local validation and tests.
  """

  @behaviour SymphonyElixir.ImageGeneration.Client

  @impl true
  @spec generate(String.t(), keyword()) :: {:ok, map()} | {:error, String.t()}
  def generate(_prompt, opts) do
    aspect_ratio = Keyword.get(opts, :aspect_ratio, "1:1")
    {width, height} = dimensions(aspect_ratio)

    svg = """
    <svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" viewBox="0 0 #{width} #{height}">
      <rect width="100%" height="100%" fill="#f7f7f8"/>
      <path d="M#{round(width * 0.62)} #{round(height * 0.16)} C#{round(width * 0.78)} #{round(height * 0.22)} #{round(width * 0.78)} #{round(height * 0.46)} #{round(width * 0.6)} #{round(height * 0.52)}" fill="none" stroke="#202123" stroke-width="8" stroke-linecap="round"/>
      <circle cx="#{round(width * 0.45)}" cy="#{round(height * 0.38)}" r="#{round(min(width, height) * 0.07)}" fill="none" stroke="#202123" stroke-width="6"/>
      <path d="M#{round(width * 0.45)} #{round(height * 0.46)} L#{round(width * 0.39)} #{round(height * 0.72)} M#{round(width * 0.45)} #{round(height * 0.48)} L#{round(width * 0.57)} #{round(height * 0.62)} M#{round(width * 0.39)} #{round(height * 0.72)} L#{round(width * 0.31)} #{round(height * 0.86)} M#{round(width * 0.39)} #{round(height * 0.72)} L#{round(width * 0.52)} #{round(height * 0.85)}" fill="none" stroke="#202123" stroke-width="7" stroke-linecap="round"/>
      <rect x="#{round(width * 0.59)}" y="#{round(height * 0.5)}" width="#{round(width * 0.18)}" height="#{round(height * 0.2)}" rx="3" fill="none" stroke="#202123" stroke-width="5"/>
      <path d="M#{round(width * 0.18)} #{round(height * 0.22)} C#{round(width * 0.32)} #{round(height * 0.2)} #{round(width * 0.42)} #{round(height * 0.24)} #{round(width * 0.54)} #{round(height * 0.19)}" fill="none" stroke="#8a8f98" stroke-width="2" stroke-dasharray="5 8"/>
      <path d="M#{round(width * 0.2)} #{round(height * 0.78)} C#{round(width * 0.36)} #{round(height * 0.82)} #{round(width * 0.53)} #{round(height * 0.8)} #{round(width * 0.76)} #{round(height * 0.86)}" fill="none" stroke="#8a8f98" stroke-width="3"/>
    </svg>
    """

    {:ok,
     %{
       url: "data:image/svg+xml;base64," <> Base.encode64(svg),
       source: "fake",
       content_type: "image/svg+xml"
     }}
  end

  defp dimensions("16:9"), do: {1536, 864}
  defp dimensions("4:5"), do: {1024, 1280}
  defp dimensions("3:4"), do: {1024, 1365}
  defp dimensions(_aspect_ratio), do: {1024, 1024}
end
