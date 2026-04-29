defmodule SymphonyElixir.ImageGeneration.Client do
  @moduledoc """
  Behaviour for image generation clients.
  """

  @callback generate(String.t(), keyword()) :: {:ok, map()} | {:error, String.t()}
end
