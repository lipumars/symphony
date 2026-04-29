defmodule SymphonyElixir.ImageGenerationTest do
  use SymphonyElixir.TestSupport

  alias SymphonyElixir.ImageGeneration
  alias SymphonyElixir.ImageGeneration.FakeClient
  alias SymphonyElixir.ImageGeneration.SocialSatirePrompt

  setup do
    previous_client = Application.get_env(:symphony_elixir, :image_generator_client)

    on_exit(fn ->
      if is_nil(previous_client) do
        Application.delete_env(:symphony_elixir, :image_generator_client)
      else
        Application.put_env(:symphony_elixir, :image_generator_client, previous_client)
      end
    end)

    :ok
  end

  test "social satire prompt package follows the skill output contract" do
    assert {:ok, package} =
             SocialSatirePrompt.build(%{
               "topic" => "打工人牛马",
               "color_mode" => "黑白",
               "aspect_ratio" => "16:9"
             })

    assert package.summary.core_issue =~ "打工人牛马"
    assert package.summary.satire_target =~ "劳动者"
    assert package.summary.color_mode == "黑白，画幅 16:9"

    assert package.final_prompt =~
             "inspired by the satirical illustration language of Spanish illustrator al-margen"

    assert package.final_prompt =~ "monochrome graphite pencil drawing"
    assert package.final_prompt =~ "Use a 16:9 aspect ratio."

    assert package.negative_prompt ==
             "no text, no slogan, no poster layout, no advertising style, no cute cartoon, no anime, no cyberpunk, no 3D render, no oil painting, no colorful fantasy, no complex background, no excessive facial expression, no gore, no celebrity portrait, no direct copy of existing al-margen artworks."
  end

  test "social satire prompt package supports all color and metaphor variants" do
    assert {:ok, accent_package} =
             SocialSatirePrompt.build(%{
               topic: "算法流量",
               color_mode: "黑白+单一强调色",
               aspect_ratio: "3:4"
             })

    assert accent_package.summary.main_metaphor =~ "手机屏幕"
    assert accent_package.final_prompt =~ "one low-saturation symbolic accent color"
    assert SocialSatirePrompt.image_prompt(accent_package) =~ "Avoid: no text"

    assert {:ok, muted_package} =
             SocialSatirePrompt.build(%{
               "topic" => "消费债务",
               "color_mode" => "彩色低饱和",
               "aspect_ratio" => "4:5"
             })

    assert muted_package.summary.main_metaphor =~ "账单"
    assert muted_package.final_prompt =~ "muted gray-toned color"

    assert {:ok, education_package} =
             SocialSatirePrompt.build(%{
               "topic" => "教育焦虑",
               "color_mode" => "not-valid",
               "aspect_ratio" => "not-valid"
             })

    assert education_package.summary.main_metaphor =~ "发条钥匙"
    assert education_package.color_mode == "黑白"
    assert education_package.aspect_ratio == "1:1"

    assert {:ok, default_package} =
             SocialSatirePrompt.build(%{"topic" => "身份标签", "color_mode" => "黑白", "aspect_ratio" => "1:1"})

    assert default_package.summary.main_metaphor =~ "巨大手掌"
  end

  test "social satire prompt package validates invalid input" do
    assert {:error, "表单参数无效。"} = SocialSatirePrompt.build(nil)

    assert {:error, "主题内容过长，请控制在 800 个字符以内。"} =
             SocialSatirePrompt.build(%{"topic" => String.duplicate("a", 801)})
  end

  test "generation returns prompt package and image through configured client" do
    Application.put_env(:symphony_elixir, :image_generator_client, FakeClient)

    assert {:ok, result} =
             ImageGeneration.generate(%{
               "topic" => "算法流量焦虑",
               "color_mode" => "黑白+单一强调色",
               "aspect_ratio" => "3:4"
             })

    assert result.package.summary.key_elements =~ "手机笼子"
    assert result.image.source == "fake"
    assert result.image.content_type == "image/svg+xml"
    assert result.image.url =~ "data:image/svg+xml"
  end

  test "generation supports env-selected fake client and size mapping" do
    previous_generator = System.get_env("SYMPHONY_IMAGE_GENERATOR")

    on_exit(fn ->
      restore_env("SYMPHONY_IMAGE_GENERATOR", previous_generator)
    end)

    System.put_env("SYMPHONY_IMAGE_GENERATOR", "fake")

    assert {:ok, result} =
             ImageGeneration.generate(%{
               "topic" => "身份标签",
               "color_mode" => "黑白",
               "aspect_ratio" => "4:5"
             })

    assert result.image.source == "fake"
    assert ImageGeneration.size_for("16:9") == "1536x864"
    assert ImageGeneration.size_for("4:5") == "1024x1280"
    assert ImageGeneration.size_for("3:4") == "1024x1365"
    assert ImageGeneration.size_for("1:1") == "1024x1024"
  end

  test "fake client renders all supported dimensions" do
    assert {:ok, square} = FakeClient.generate("", aspect_ratio: "1:1")
    assert {:ok, portrait} = FakeClient.generate("", aspect_ratio: "3:4")
    assert {:ok, vertical} = FakeClient.generate("", aspect_ratio: "4:5")
    assert {:ok, wide} = FakeClient.generate("", aspect_ratio: "16:9")

    assert square.url =~ "data:image/svg+xml;base64"
    assert portrait.url =~ "data:image/svg+xml;base64"
    assert vertical.url =~ "data:image/svg+xml;base64"
    assert wide.url =~ "data:image/svg+xml;base64"
  end

  test "generation validates missing topic before calling image client" do
    Application.put_env(:symphony_elixir, :image_generator_client, FakeClient)

    assert {:error, "请输入关键词或主题。"} =
             ImageGeneration.generate(%{"topic" => "", "color_mode" => "黑白", "aspect_ratio" => "1:1"})
  end
end
