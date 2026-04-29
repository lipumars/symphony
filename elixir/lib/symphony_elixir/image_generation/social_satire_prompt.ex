defmodule SymphonyElixir.ImageGeneration.SocialSatirePrompt do
  @moduledoc """
  Builds prompt packages using the social-satire illustration skill contract.
  """

  @negative_prompt "no text, no slogan, no poster layout, no advertising style, no cute cartoon, no anime, no cyberpunk, no 3D render, no oil painting, no colorful fantasy, no complex background, no excessive facial expression, no gore, no celebrity portrait, no direct copy of existing al-margen artworks."

  @color_modes ["黑白", "黑白+单一强调色", "彩色低饱和"]
  @aspect_ratios ["1:1", "3:4", "4:5", "16:9"]
  @param_atoms %{"topic" => :topic, "color_mode" => :color_mode, "aspect_ratio" => :aspect_ratio}

  @type package :: %{
          topic: String.t(),
          color_mode: String.t(),
          aspect_ratio: String.t(),
          summary: %{atom() => String.t()},
          final_prompt: String.t(),
          negative_prompt: String.t()
        }

  @spec color_modes() :: [String.t()]
  def color_modes, do: @color_modes

  @spec aspect_ratios() :: [String.t()]
  def aspect_ratios, do: @aspect_ratios

  @spec build(map()) :: {:ok, package()} | {:error, String.t()}
  def build(params) when is_map(params) do
    topic =
      params
      |> string_param("topic")
      |> String.trim()

    color_mode = normalize_choice(string_param(params, "color_mode"), @color_modes, "黑白")
    aspect_ratio = normalize_choice(string_param(params, "aspect_ratio"), @aspect_ratios, "1:1")

    cond do
      topic == "" ->
        {:error, "请输入关键词或主题。"}

      String.length(topic) > 800 ->
        {:error, "主题内容过长，请控制在 800 个字符以内。"}

      true ->
        {:ok, package(topic, color_mode, aspect_ratio)}
    end
  end

  def build(_params), do: {:error, "表单参数无效。"}

  @spec image_prompt(package()) :: String.t()
  def image_prompt(%{final_prompt: final_prompt, negative_prompt: negative_prompt}) do
    final_prompt <> "\nAvoid: " <> negative_prompt
  end

  defp string_param(params, key) do
    value = Map.get(params, key) || Map.get(params, Map.fetch!(@param_atoms, key)) || ""

    if is_binary(value), do: value, else: to_string(value)
  end

  defp normalize_choice(value, allowed, fallback) do
    if value in allowed, do: value, else: fallback
  end

  defp package(topic, color_mode, aspect_ratio) do
    metaphor = metaphor_for(topic)
    summary = summary(topic, metaphor, color_mode, aspect_ratio)

    %{
      topic: topic,
      color_mode: color_mode,
      aspect_ratio: aspect_ratio,
      summary: summary,
      final_prompt: final_prompt(topic, metaphor, color_mode, aspect_ratio),
      negative_prompt: @negative_prompt
    }
  end

  defp summary(topic, metaphor, color_mode, aspect_ratio) do
    %{
      core_issue: "围绕「#{topic}」的社会压力、利益交换和个体处境。",
      satire_target: metaphor.satire_target,
      visual_claim: "让一个普通人在异常动作中暴露「#{topic}」背后的悖论。",
      main_metaphor: metaphor.main_metaphor,
      key_elements: Enum.join(metaphor.elements, "、"),
      composition: "单人主体居中偏下，系统性物件占据上方或侧面，留出大面积空白制造冷感。",
      color_mode: color_mode <> "，画幅 " <> aspect_ratio
    }
  end

  defp final_prompt(topic, metaphor, color_mode, aspect_ratio) do
    color_sentence = color_sentence(color_mode)

    """
    Create a one-panel social satire concept illustration about "#{topic}". Show one restrained human figure being #{metaphor.action} by #{metaphor.force_object}, with #{metaphor.supporting_object} acting as the symbolic pressure of the system. The scene should be a clear visual paradox, not decorative: realistic anatomy with subtly distorted proportions, a minimal background, and a quiet expression that makes the social cost visible. Use only these key elements: #{Enum.join(metaphor.english_elements, ", ")}. The composition should place the human figure slightly low in the frame with strong empty space around the controlling object. This image is inspired by the satirical illustration language of Spanish illustrator al-margen, monochrome graphite pencil drawing, charcoal shading, fine hatching, surreal social metaphor, clean negative space, restrained human figures, cold humor, quiet discomfort, paper texture, minimal background. #{color_sentence} Use a #{aspect_ratio} aspect ratio.
    """
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp color_sentence("黑白") do
    "Use full grayscale, pencil linework, charcoal shadows, and visible paper grain."
  end

  defp color_sentence("黑白+单一强调色") do
    "Use mostly black and white with one low-saturation symbolic accent color only."
  end

  defp color_sentence("彩色低饱和") do
    "Use muted gray-toned color only on the key metaphor objects, avoiding bright commercial illustration."
  end

  defp metaphor_for(topic) do
    normalized = String.downcase(topic)

    cond do
      contains_any?(normalized, ["打工", "牛马", "工作", "加班", "996", "职场", "老板"]) ->
        %{
          satire_target: "把劳动者压缩成效率指标的生产逻辑。",
          main_metaphor: "一枚巨大的考勤印章把人压成楼梯。",
          elements: ["疲惫的人", "考勤印章", "楼梯", "细线"],
          english_elements: ["a tired office worker", "a giant attendance stamp", "a staircase", "thin control strings"],
          action: "pressed into a staircase",
          force_object: "a giant attendance stamp",
          supporting_object: "thin control strings"
        }

      contains_any?(normalized, ["手机", "流量", "网红", "算法", "平台", "社媒", "注意力"]) ->
        %{
          satire_target: "用流量和算法奖励驯化人的注意力系统。",
          main_metaphor: "手机屏幕像笼子一样喂养又囚禁人。",
          elements: ["低头的人", "手机笼子", "点赞诱饵", "细线"],
          english_elements: ["a hunched person", "a phone-shaped cage", "a small like-icon bait", "thin strings"],
          action: "fed and trapped",
          force_object: "a phone-shaped cage",
          supporting_object: "a small like-icon bait"
        }

      contains_any?(normalized, ["钱", "消费", "购物", "房贷", "债", "价格", "资本"]) ->
        %{
          satire_target: "把安全感包装成消费和债务的交换机制。",
          main_metaphor: "账单像餐具一样切割人的影子。",
          elements: ["坐着的人", "账单餐具", "购物标签", "断裂影子"],
          english_elements: ["a seated person", "bill-shaped cutlery", "a shopping label", "a broken shadow"],
          action: "served as a meal",
          force_object: "bill-shaped cutlery",
          supporting_object: "a shopping label"
        }

      contains_any?(normalized, ["焦虑", "教育", "考试", "孩子", "内卷", "竞争", "压力"]) ->
        %{
          satire_target: "把成长改造成竞速和筛选的压力装置。",
          main_metaphor: "发条钥匙把人拧进越来越小的圆环。",
          elements: ["年轻人", "发条钥匙", "收紧圆环", "时钟裂纹"],
          english_elements: ["a young person", "a wind-up key", "a tightening hoop", "clock cracks"],
          action: "wound tighter",
          force_object: "a large wind-up key",
          supporting_object: "a tightening hoop"
        }

      true ->
        %{
          satire_target: "把个体经验变成可管理、可消费、可展示对象的系统。",
          main_metaphor: "一只巨大手掌用标签和线牵引沉默的人。",
          elements: ["沉默的人", "巨大手掌", "标签", "细线"],
          english_elements: ["a silent human figure", "a giant hand", "a paper label", "thin control strings"],
          action: "pulled into a labeled pose",
          force_object: "a giant hand",
          supporting_object: "a paper label"
        }
    end
  end

  defp contains_any?(text, needles) do
    Enum.any?(needles, &String.contains?(text, &1))
  end
end
