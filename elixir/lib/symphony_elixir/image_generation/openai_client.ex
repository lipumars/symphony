defmodule SymphonyElixir.ImageGeneration.OpenAIClient do
  @moduledoc """
  Generates images through the OpenAI Images API.
  """

  @behaviour SymphonyElixir.ImageGeneration.Client

  @endpoint "https://api.openai.com/v1/images/generations"
  @default_model "gpt-image-2"
  @default_quality "low"

  @impl true
  @spec generate(String.t(), keyword()) :: {:ok, map()} | {:error, String.t()}
  def generate(prompt, opts) when is_binary(prompt) do
    with {:ok, api_key} <- api_key(opts),
         {:ok, response} <- request_image(api_key, prompt, opts) do
      parse_response(response)
    end
  end

  def generate(_prompt, _opts), do: {:error, "图片提示词无效。"}

  defp api_key(opts) do
    key =
      opts[:api_key] ||
        Application.get_env(:symphony_elixir, :openai_api_key) ||
        System.get_env("OPENAI_API_KEY")

    case key do
      key when is_binary(key) ->
        key = String.trim(key)
        if key == "", do: {:error, "未配置 OPENAI_API_KEY。"}, else: {:ok, key}

      _ ->
        {:error, "未配置 OPENAI_API_KEY。"}
    end
  end

  defp request_image(api_key, prompt, opts) do
    case Req.post(@endpoint,
           headers: [{"authorization", "Bearer " <> api_key}],
           json: payload(prompt, opts),
           receive_timeout: 180_000
         ) do
      {:ok, %Req.Response{status: status} = response} when status in 200..299 ->
        {:ok, response}

      {:ok, %Req.Response{} = response} ->
        {:error, api_error(response.body, response.status)}

      {:error, reason} ->
        {:error, "图片生成请求失败：#{inspect(reason)}"}
    end
  end

  defp payload(prompt, opts) do
    %{
      model: model(),
      prompt: prompt,
      size: Keyword.get(opts, :size, "1024x1024"),
      quality: image_quality(),
      output_format: "png"
    }
  end

  defp model do
    :symphony_elixir
    |> Application.get_env(:openai_image_model, System.get_env("OPENAI_IMAGE_MODEL") || @default_model)
    |> to_string()
  end

  defp image_quality do
    :symphony_elixir
    |> Application.get_env(:openai_image_quality, System.get_env("OPENAI_IMAGE_QUALITY") || @default_quality)
    |> to_string()
  end

  defp parse_response(%Req.Response{body: %{"data" => [%{"b64_json" => b64_json} | _]}})
       when is_binary(b64_json) do
    {:ok, %{url: "data:image/png;base64," <> b64_json, source: model(), content_type: "image/png"}}
  end

  defp parse_response(%Req.Response{body: %{"data" => [%{"url" => url} | _]}}) when is_binary(url) do
    {:ok, %{url: url, source: model(), content_type: "image/png"}}
  end

  defp parse_response(_response), do: {:error, "图片生成响应中没有可用图片。"}

  defp api_error(%{"error" => %{"message" => message}}, status) when is_binary(message) do
    "OpenAI 图片生成失败（HTTP #{status}）：#{message}"
  end

  defp api_error(_body, status), do: "OpenAI 图片生成失败（HTTP #{status}）。"
end
