class Components::Owner::BrandQuestion::Colors < Components::Base
  include Components::Form::Styles

  HEADING_ID = "form-heading".freeze
  TITLE = "As cores da sua página".freeze
  SUBTITLE = "Escolha o fundo e o destaque. Os cartões e a cor do texto saem sozinhos.".freeze
  SUGGEST_SUBTITLE = "Estas combinam com a sua logo.".freeze
  BACKGROUND_LABEL = "Fundo".freeze
  BACKGROUND_HINT = "A cor que veste a página".freeze
  ACCENT_LABEL = "Destaque".freeze
  ACCENT_HINT = "Botão principal e o que está selecionado".freeze
  REVEAL_LABEL = "Escolher outras cores".freeze

  ROOT_CLASS = "leading-[normal]".freeze
  SPLIT_CLASS = "flex flex-col gap-3.5 lg:grid lg:grid-cols-[minmax(0,1fr)_620px] lg:items-start lg:gap-0".freeze
  CONTENT_CLASS = "flex flex-col gap-3.5 lg:max-w-[560px]".freeze
  PREVIEW_COLUMN_CLASS = "lg:w-[620px]".freeze
  HEADING_BLOCK_CLASS = "flex flex-col gap-2".freeze
  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink lg:text-[36px]".freeze
  SUBTITLE_CLASS = "text-[14px] leading-[1.5] text-ink-muted lg:text-[16px]".freeze
  COMBOS_BLOCK_CLASS = "flex flex-col gap-3.5 pb-1".freeze
  REVEAL_BUTTON_CLASS = "flex min-h-11 items-center justify-center rounded-xl border-[1.5px] border-line-strong text-[14px] font-extrabold text-ink".freeze
  GROUP_CARD_CLASS = "rounded-2xl border border-line bg-surface p-4 in-data-panel:rounded-none in-data-panel:border-0 in-data-panel:p-0".freeze
  DETAIL_WRAPPER_CLASS = "hidden".freeze
  DETAIL_GROUP_CLASS = "flex flex-col gap-3.5".freeze

  def initialize(tenant:, branding:, suggest_combos: false)
    @tenant = tenant
    @branding = branding
    @suggest_combos = suggest_combos
  end

  def view_template
    div(class: ROOT_CLASS, data: { controller: "color-swatch",
      action: "turbo:frame-load->color-swatch#arrive turbo:before-frame-render->color-swatch#preloadSwatches" }) do
      div(class: SPLIT_CLASS) do
        div(class: CONTENT_CLASS) do
          div(class: HEADING_BLOCK_CLASS) do
            h1(id: HEADING_ID, class: TITLE_CLASS) { TITLE }
            render_subtitle
          end
          if @suggest_combos
            render_combos_block
            render_detail_groups(hidden: true)
          else
            render_detail_groups(hidden: false)
          end
        end
        div(class: PREVIEW_COLUMN_CLASS) { render Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding, live: true) }
      end
    end
  end

  private

  def render_subtitle
    return p(class: SUBTITLE_CLASS) { SUBTITLE } unless @suggest_combos

    div(data: { combos: true }) do
      p(class: SUBTITLE_CLASS, data: { suggestion_source: "default" }) { SUBTITLE }
      p(class: SUBTITLE_CLASS, hidden: true, data: { suggestion_source: "logo" }) { SUGGEST_SUBTITLE }
    end
  end

  def render_combos_block
    div(class: COMBOS_BLOCK_CLASS, data: { combos: true, action: "change->color-swatch#choose" }) do
      render Components::Form::ColorCombos.new(combos: Branding::Combos.new(brand: nil).to_a)
      button(type: "button", class: REVEAL_BUTTON_CLASS, data: { reveal_colors: true, action: "click->color-swatch#reveal" }) { REVEAL_LABEL }
    end
  end

  def render_detail_groups(hidden:)
    div(class: hidden ? DETAIL_WRAPPER_CLASS : nil, data: hidden ? { color_detail: true } : {}) do
      div(class: DETAIL_GROUP_CLASS) do
        render_group(:background_hex, BACKGROUND_LABEL, BACKGROUND_HINT, @branding.background_hex, fallback: Branding::Palette::STARTING.fetch(:background_hex))
        render_group(:accent_hex, ACCENT_LABEL, ACCENT_HINT, @branding.accent_hex, fallback: Branding::Palette::STARTING.fetch(:accent_hex))
      end
    end
  end

  def render_group(attribute, label, hint, selected, fallback:)
    div(class: GROUP_CARD_CLASS, data: { action: "change->color-swatch#choose" }) do
      render Components::Form::ColorSwatches.new(label: label, hint: hint, attribute: attribute, selected: selected, fallback: fallback,
        background: attribute == :accent_hex ? @branding.background_hex : nil)
      render Components::Form::Errors.new(messages: @branding.errors[attribute])
    end
  end
end
