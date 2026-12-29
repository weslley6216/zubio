class Components::Owner::Onboarding::Preview < Components::Base
  include Components::Form::Styles

  PREVIEW_LABEL = "Sua página fica assim".freeze
  DESKTOP_LABEL = "Prévia da sua página".freeze
  PREVIEW_PROMPT = "Escolha o serviço".freeze
  DESKTOP_PROMPT = "Horários a definir".freeze
  PREVIEW_SERVICE_NAME = "Seu serviço".freeze
  PREVIEW_DURATION = "40 min".freeze
  PREVIEW_PRICE = "R$ 50".freeze
  PREVIEW_BOOK = "Agendar".freeze
  PHONE_CARDS = 2
  DESKTOP_CARDS = 4
  BROWSER_DOTS = 3

  PREVIEW_CLASS = "flex flex-col gap-3.5 journey:leading-[normal]".freeze
  PREVIEW_LABEL_CLASS = "#{SECTION_LABEL} text-ink-subtle journey:text-[12px]".freeze
  PHONE_ONLY_CLASS = "journey:hidden".freeze
  DESKTOP_ONLY_CLASS = "hidden journey:inline".freeze
  FRAME_CLASS = "journey:overflow-hidden journey:rounded-[18px] journey:bg-surface journey:shadow-[0_14px_40px_rgba(14,26,36,0.12)]".freeze
  BROWSER_BAR_CLASS = "hidden items-center gap-[7px] px-4 py-3 journey:flex".freeze
  BROWSER_DOT_CLASS = "h-[9px] w-[9px] flex-none rounded-full bg-line-strong".freeze
  ADDRESS_CLASS = "ml-2 min-w-0 flex-1 truncate rounded-full border border-line px-3.5 py-1.5 text-[12px] text-ink-muted".freeze
  PANEL_LAYOUT_CLASS = "flex flex-col gap-3.5 rounded-2xl p-4 journey:gap-4.5 journey:rounded-none journey:p-6".freeze
  THEMED_PANEL_CLASS = "#{PANEL_LAYOUT_CLASS} bg-(--theme-bg) text-(--theme-on-bg)".freeze
  BLANK_PANEL_CLASS = "#{PANEL_LAYOUT_CLASS} bg-surface text-ink".freeze
  IDENTITY_ROW_CLASS = "flex items-center gap-3 journey:gap-3.5".freeze
  IDENTITY_TEXT_CLASS = "flex min-w-0 flex-col gap-0.5 journey:gap-[3px]".freeze
  PREVIEW_NAME_CLASS = "text-[16px] font-extrabold journey:truncate journey:text-[20px]".freeze
  PROMPT_CLASS = "text-[12px] journey:text-[13px]".freeze
  THEMED_PROMPT_CLASS = "#{PROMPT_CLASS} text-(--theme-on-bg-muted)".freeze
  BLANK_PROMPT_CLASS = "#{PROMPT_CLASS} text-ink-muted".freeze
  CARDS_ROW_CLASS = "flex items-center gap-2.5 in-data-customizing:hidden journey:grid journey:grid-cols-2 journey:items-stretch journey:gap-3".freeze
  SERVICE_CARD_CLASS = "min-h-21 in-data-panel:min-h-0 flex-1 flex-col justify-between rounded-xl bg-(--theme-card) p-3 text-(--theme-on-card) journey:min-h-24 journey:rounded-[13px] journey:gap-2.5 journey:p-3.5".freeze
  PHONE_CARD_CLASS = "flex #{SERVICE_CARD_CLASS}".freeze
  DESKTOP_CARD_CLASS = "hidden journey:flex #{SERVICE_CARD_CLASS}".freeze
  BLANK_CARD_CLASS = "min-h-24 rounded-[13px] border-[1.5px] border-dashed border-ink-muted/40".freeze
  THEMED_BLANK_CARD_CLASS = "min-h-24 rounded-[13px] border-[1.5px] border-dashed border-(--theme-on-bg-muted)/40".freeze
  SERVICE_NAME_CLASS = "text-[14px] font-extrabold wrap-anywhere journey:text-[15px]".freeze
  SERVICE_META_ROW_CLASS = "flex items-center justify-between".freeze
  SERVICE_DURATION_CLASS = "text-[12px] text-(--theme-on-card-muted) journey:text-[13px]".freeze
  SERVICE_PRICE_CLASS = "text-[13px] font-extrabold journey:text-[14px]".freeze
  PREVIEW_BOOK_CLASS = "flex min-h-11 items-center justify-center rounded-xl bg-(--theme-accent) text-[14px] font-extrabold text-(--theme-on-accent) journey:min-h-11.5 journey:text-[15px]".freeze
  PREVIEW_LOGO_CLASS = "#{Components::Owner::Emblem::SIZES.fetch(:preview)} #{Components::Owner::Emblem::IMAGE_CLASS}".freeze

  def initialize(tenant:, branding:, live: false, blank: false)
    @tenant = tenant
    @branding = branding
    @live = live
    @blank = blank
  end

  def view_template
    div(class: PREVIEW_CLASS, data: logo_sync_data) do
      p(class: PREVIEW_LABEL_CLASS) { render_by_width(PREVIEW_LABEL, DESKTOP_LABEL) }
      div(class: FRAME_CLASS) do
        render_browser_bar
        render_panel
      end
    end
  end

  private

  def logo_sync_data
    return {} if @live
    return { controller: "preview-logo", action: "logo:changed@window->preview-logo#sync" } if @blank

    {
      controller: "preview-logo onboarding-preview",
      action: "logo:changed@window->preview-logo#sync onboarding:draftchanged@window->onboarding-preview#render"
    }
  end

  def render_by_width(phone_text, desktop_text)
    span(class: PHONE_ONLY_CLASS) { phone_text }
    span(class: DESKTOP_ONLY_CLASS) { desktop_text }
  end

  def render_browser_bar
    div(class: BROWSER_BAR_CLASS) do
      BROWSER_DOTS.times { span(class: BROWSER_DOT_CLASS) }
      span(class: ADDRESS_CLASS, data: { preview_address: true, "brand-address-target": "address" }) { @tenant.canonical_host }
    end
  end

  def render_panel
    div(class: @blank ? BLANK_PANEL_CLASS : THEMED_PANEL_CLASS, data: panel_data) do
      render_identity
      render_cards
      span(class: PREVIEW_BOOK_CLASS, data: { preview_role: "book" }) { PREVIEW_BOOK } unless @blank
    end
  end

  def render_identity
    div(class: IDENTITY_ROW_CLASS) do
      render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :preview, tone: :card)
      img(alt: "", hidden: true, class: PREVIEW_LOGO_CLASS, data: { brand_logo_slot: true })
      div(class: IDENTITY_TEXT_CLASS) do
        span(class: PREVIEW_NAME_CLASS, data: { brand_name: true }) { @tenant.name }
        span(class: @blank ? BLANK_PROMPT_CLASS : THEMED_PROMPT_CLASS) { render_prompt }
      end
    end
  end

  def render_prompt
    span(class: PHONE_ONLY_CLASS) { PREVIEW_PROMPT }
    span(class: DESKTOP_ONLY_CLASS, data: desktop_prompt_data) { DESKTOP_PROMPT }
  end

  def desktop_prompt_data
    dynamic? ? { preview_prompt: true } : {}
  end

  def panel_data
    return {} unless @live

    { "color-swatch-target": "preview", preview_bg: preview_bg, preview_accent: @branding.accent_hex }
  end

  def render_cards
    return div(class: CARDS_ROW_CLASS) { render_blank_cards } if @blank
    return div(class: CARDS_ROW_CLASS) { render_service_cards } if @live

    render_dynamic_cards
  end

  def render_dynamic_cards
    div(class: CARDS_ROW_CLASS, data: { preview_cards: true }) { render_blank_cards(THEMED_BLANK_CARD_CLASS) }
    template(data: { preview_card_template: true }) { render_card_template }
  end

  def render_card_template
    div(class: DESKTOP_CARD_CLASS, data: { preview_card: true }) do
      span(class: SERVICE_NAME_CLASS, data: { preview_card_name: true })
      div(class: SERVICE_META_ROW_CLASS) do
        span(class: SERVICE_DURATION_CLASS, data: { preview_card_duration: true })
        span(class: SERVICE_PRICE_CLASS, data: { preview_card_price: true })
      end
    end
  end

  def render_blank_cards(card_class = BLANK_CARD_CLASS)
    DESKTOP_CARDS.times { div(class: card_class, data: { preview_blank_card: true }) }
  end

  def render_service_cards
    DESKTOP_CARDS.times { |index| render_service_card(index < PHONE_CARDS ? PHONE_CARD_CLASS : DESKTOP_CARD_CLASS) }
  end

  def dynamic?
    !@blank && !@live
  end

  def render_service_card(card_class)
    div(class: card_class, data: { preview_card: true }) do
      span(class: SERVICE_NAME_CLASS) { PREVIEW_SERVICE_NAME }
      div(class: SERVICE_META_ROW_CLASS) do
        span(class: SERVICE_DURATION_CLASS) { PREVIEW_DURATION }
        span(class: SERVICE_PRICE_CLASS) { PREVIEW_PRICE }
      end
    end
  end

  def preview_bg = @branding.background_hex.presence || "none"
end
