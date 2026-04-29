defmodule SymphonyElixir.ImageGeneratorLiveTest do
  use SymphonyElixir.TestSupport

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias SymphonyElixir.ImageGeneration.FakeClient

  @endpoint SymphonyElixirWeb.Endpoint

  setup do
    endpoint_config = Application.get_env(:symphony_elixir, SymphonyElixirWeb.Endpoint, [])
    previous_client = Application.get_env(:symphony_elixir, :image_generator_client)

    Application.put_env(:symphony_elixir, :image_generator_client, FakeClient)

    on_exit(fn ->
      Application.put_env(:symphony_elixir, SymphonyElixirWeb.Endpoint, endpoint_config)

      if is_nil(previous_client) do
        Application.delete_env(:symphony_elixir, :image_generator_client)
      else
        Application.put_env(:symphony_elixir, :image_generator_client, previous_client)
      end
    end)

    :ok
  end

  test "image generator page completes form to image result flow" do
    start_test_endpoint()

    {:ok, view, html} = live(build_conn(), "/image-generator")
    assert html =~ "社会讽刺图片生成器"
    assert html =~ "generator[topic]"
    assert html =~ "generator[color_mode]"
    assert html =~ "generator[aspect_ratio]"

    html =
      view
      |> form("#generator-form",
        generator: %{
          topic: "打工人牛马",
          color_mode: "黑白",
          aspect_ratio: "16:9"
        }
      )
      |> render_submit()

    assert html =~ "【设计摘要】"
    assert html =~ "核心议题："
    assert html =~ "【最终生图提示词】"
    assert html =~ "【负面提示词】"
    assert html =~ "data:image/svg+xml"
    assert html =~ "Generated social satire illustration"
  end

  test "image generator page shows validation errors" do
    start_test_endpoint()

    {:ok, view, _html} = live(build_conn(), "/image-generator")

    html =
      view
      |> form("#generator-form", generator: %{topic: "", color_mode: "黑白", aspect_ratio: "1:1"})
      |> render_submit()

    assert html =~ "请输入关键词或主题。"
    refute html =~ "【最终生图提示词】"
  end

  defp start_test_endpoint do
    endpoint_config =
      :symphony_elixir
      |> Application.get_env(SymphonyElixirWeb.Endpoint, [])
      |> Keyword.merge(server: false, secret_key_base: String.duplicate("s", 64))

    Application.put_env(:symphony_elixir, SymphonyElixirWeb.Endpoint, endpoint_config)
    start_supervised!({SymphonyElixirWeb.Endpoint, []})
  end
end
