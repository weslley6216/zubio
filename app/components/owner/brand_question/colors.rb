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
  PREVIEW_LABEL = "Sua página fica assim".freeze
  PREVIEW_PROMPT = "Escolha o serviço".freeze
  PREVIEW_SERVICE_NAME = "Seu serviço".freeze
  PREVIEW_DURATION = "40 min".freeze
  PREVIEW_PRICE = "R$ 50".freeze
  PREVIEW_BOOK = "Agendar".freeze

  ROOT_CLASS = "flex flex-col gap-3.5 leading-[normal]".freeze
  HEADING_BLOCK_CLASS = "flex flex-col gap-2".freeze
  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink".freeze
  SUBTITLE_CLASS = "text-[14px] leading-[1.5] text-ink-muted".freeze
  COMBOS_BLOCK_CLASS = "flex flex-col gap-3.5 pb-1".freeze
  REVEAL_BUTTON_CLASS = "flex min-h-11 items-center justify-center rounded-xl border-[1.5px] border-line-strong text-[14px] font-extrabold text-ink".freeze
  GROUP_CARD_CLASS = "rounded-2xl border border-line bg-surface p-4 in-data-panel:rounded-none in-data-panel:border-0 in-data-panel:p-0".freeze
  DETAIL_WRAPPER_CLASS = "hidden".freeze
  DETAIL_GROUP_CLASS = "flex flex-col gap-3.5".freeze
  PREVIEW_CLASS = "flex flex-col gap-3.5".freeze
  PREVIEW_LABEL_CLASS = "#{SECTION_LABEL} text-ink-subtle".freeze
  PREVIEW_PANEL_CLASS = "flex flex-col gap-3.5 rounded-2xl bg-(--theme-bg) p-4 text-(--theme-on-bg)".freeze
  IDENTITY_ROW_CLASS = "flex items-center gap-3".freeze
  IDENTITY_TEXT_CLASS = "flex min-w-0 flex-col gap-0.5".freeze
  PREVIEW_NAME_CLASS = "text-[16px] font-extrabold".freeze
  PREVIEW_PROMPT_CLASS = "text-[12px] text-(--theme-on-bg-muted)".freeze
  CARDS_ROW_CLASS = "flex items-center gap-2.5".freeze
  SERVICE_CARD_CLASS = "flex min-h-21 in-data-panel:min-h-0 flex-1 flex-col justify-between rounded-xl bg-(--theme-card) p-3 text-(--theme-on-card)".freeze
  SERVICE_NAME_CLASS = "text-[14px] font-extrabold".freeze
  SERVICE_META_ROW_CLASS = "flex items-center justify-between".freeze
  SERVICE_DURATION_CLASS = "text-[12px] text-(--theme-on-card-muted)".freeze
  SERVICE_PRICE_CLASS = "text-[13px] font-extrabold".freeze
  PREVIEW_BOOK_CLASS = "flex min-h-11 items-center justify-center rounded-xl bg-(--theme-accent) text-[14px] font-extrabold text-(--theme-on-accent)".freeze
  PREVIEW_LOGO_CLASS = "#{Components::Owner::Emblem::SIZES.fetch(:preview)} #{Components::Owner::Emblem::IMAGE_CLASS}".freeze

  def initialize(tenant:, branding:, suggest_combos: false)
    @tenant = tenant
    @branding = branding
    @suggest_combos = suggest_combos
  end

  def view_template
    div(class: ROOT_CLASS, data: { controller: "color-swatch",
      action: "turbo:frame-load->color-swatch#arrive turbo:before-frame-render->color-swatch#preloadSwatches" }) do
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
      render_preview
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
        render_group(:brand_background, BACKGROUND_LABEL, BACKGROUND_HINT, @branding.brand_background, fallback: Branding::Palette::STARTING.fetch(:brand_background))
        render_group(:brand_600, ACCENT_LABEL, ACCENT_HINT, @branding.brand_600, fallback: Branding::Palette::STARTING.fetch(:brand_600))
      end
    end
  end

  def render_group(attribute, label, hint, selected, fallback:)
    div(class: GROUP_CARD_CLASS, data: { action: "change->color-swatch#choose" }) do
      render Components::Form::ColorSwatches.new(label: label, hint: hint, attribute: attribute, selected: selected, fallback: fallback,
        background: attribute == :brand_600 ? @branding.brand_background : nil)
      render Components::Form::Errors.new(messages: @branding.errors[attribute])
    end
  end

  def render_preview
    div(class: PREVIEW_CLASS) do
      p(class: PREVIEW_LABEL_CLASS) { PREVIEW_LABEL }
      div(class: PREVIEW_PANEL_CLASS, data: { "color-swatch-target": "preview", preview_bg: preview_bg, preview_accent: @branding.brand_600 }) do
        div(class: IDENTITY_ROW_CLASS) do
          render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :preview, tone: :card)
          img(alt: "", hidden: true, class: PREVIEW_LOGO_CLASS, data: { brand_logo_slot: true })
          div(class: IDENTITY_TEXT_CLASS) do
            span(class: PREVIEW_NAME_CLASS, data: { brand_name: true }) { @tenant.name }
            span(class: PREVIEW_PROMPT_CLASS) { PREVIEW_PROMPT }
          end
        end
        div(class: CARDS_ROW_CLASS) { 2.times { render_service_card } }
        span(class: PREVIEW_BOOK_CLASS, data: { preview_role: "book" }) { PREVIEW_BOOK }
      end
    end
  end

  def render_service_card
    div(class: SERVICE_CARD_CLASS) do
      span(class: SERVICE_NAME_CLASS) { PREVIEW_SERVICE_NAME }
      div(class: SERVICE_META_ROW_CLASS) do
        span(class: SERVICE_DURATION_CLASS) { PREVIEW_DURATION }
        span(class: SERVICE_PRICE_CLASS) { PREVIEW_PRICE }
      end
    end
  end

  def preview_bg = @branding.brand_background.presence || "none"
end
