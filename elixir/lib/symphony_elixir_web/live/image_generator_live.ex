defmodule SymphonyElixirWeb.ImageGeneratorLive do
  @moduledoc """
  LiveView for the social-satire image generator.
  """

  use Phoenix.LiveView, layout: {SymphonyElixirWeb.Layouts, :app}

  alias SymphonyElixir.ImageGeneration
  alias SymphonyElixir.ImageGeneration.SocialSatirePrompt

  @defaults %{"topic" => "", "color_mode" => "黑白", "aspect_ratio" => "1:1"}

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:form, @defaults)
     |> assign(:result, nil)
     |> assign(:error, nil)
     |> assign(:color_modes, SocialSatirePrompt.color_modes())
     |> assign(:aspect_ratios, SocialSatirePrompt.aspect_ratios())}
  end

  @impl true
  def handle_event("generate", %{"generator" => params}, socket) do
    form = Map.merge(@defaults, params)

    case ImageGeneration.generate(form) do
      {:ok, result} ->
        {:noreply,
         socket
         |> assign(:form, form)
         |> assign(:result, result)
         |> assign(:error, nil)}

      {:error, message} ->
        {:noreply,
         socket
         |> assign(:form, form)
         |> assign(:result, nil)
         |> assign(:error, message)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <section class="generator-shell">
      <header class="generator-header">
        <div>
          <p class="eyebrow">Social Satire Illustration</p>
          <h1 class="generator-title">社会讽刺图片生成器</h1>
        </div>
        <a class="subtle-button generator-nav" href="/">Dashboard</a>
      </header>

      <div class="generator-grid">
        <section class="generator-panel">
          <form id="generator-form" phx-submit="generate" class="generator-form">
            <label class="field">
              <span class="field-label">关键词或主题</span>
              <textarea
                id="generator_topic"
                name="generator[topic]"
                rows="7"
                maxlength="800"
                placeholder="打工人牛马"
              ><%= @form["topic"] %></textarea>
            </label>

            <div class="form-row">
              <label class="field">
                <span class="field-label">画面模式</span>
                <select id="generator_color_mode" name="generator[color_mode]">
                  <option
                    :for={mode <- @color_modes}
                    value={mode}
                    selected={@form["color_mode"] == mode}
                  >
                    <%= mode %>
                  </option>
                </select>
              </label>

              <label class="field">
                <span class="field-label">画幅</span>
                <select id="generator_aspect_ratio" name="generator[aspect_ratio]">
                  <option
                    :for={ratio <- @aspect_ratios}
                    value={ratio}
                    selected={@form["aspect_ratio"] == ratio}
                  >
                    <%= ratio %>
                  </option>
                </select>
              </label>
            </div>

            <button type="submit" class="generate-button" phx-disable-with="生成中...">
              生成图片
            </button>
          </form>

          <%= if @error do %>
            <div class="generator-error" role="alert"><%= @error %></div>
          <% end %>
        </section>

        <section class="generator-output" aria-live="polite">
          <%= if @result do %>
            <div class="generated-image-frame">
              <img src={@result.image.url} alt="Generated social satire illustration" />
            </div>

            <section class="prompt-package">
              <h2>【设计摘要】</h2>
              <dl class="summary-list">
                <dt>核心议题：</dt>
                <dd><%= @result.package.summary.core_issue %></dd>
                <dt>讽刺对象：</dt>
                <dd><%= @result.package.summary.satire_target %></dd>
                <dt>视觉命题：</dt>
                <dd><%= @result.package.summary.visual_claim %></dd>
                <dt>主隐喻：</dt>
                <dd><%= @result.package.summary.main_metaphor %></dd>
                <dt>关键元素：</dt>
                <dd><%= @result.package.summary.key_elements %></dd>
                <dt>构图方式：</dt>
                <dd><%= @result.package.summary.composition %></dd>
                <dt>色彩模式：</dt>
                <dd><%= @result.package.summary.color_mode %></dd>
              </dl>

              <h2>【最终生图提示词】</h2>
              <pre class="code-panel"><%= @result.package.final_prompt %></pre>

              <h2>【负面提示词】</h2>
              <pre class="code-panel"><%= @result.package.negative_prompt %></pre>
            </section>
          <% else %>
            <div class="generator-empty">
              <span class="empty-mark"></span>
              <p>等待生成结果</p>
            </div>
          <% end %>
        </section>
      </div>
    </section>
    """
  end
end
