class Components::Owner::Onboarding::Preview < Components::Base
  include Components::Form::Styles

  PREVIEW_LABEL = "Sua página fica assim".freeze
  PREVIEW_PROMPT = "Escolha o serviço".freeze
  PREVIEW_SERVICE_NAME = "Seu serviço".freeze
  PREVIEW_DURATION = "40 min".freeze
  PREVIEW_PRICE = "R$ 50".freeze
  PREVIEW_BOOK = "Agendar".freeze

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

  def initialize(tenant:, branding:, live: false)
    @tenant = tenant
    @branding = branding
    @live = live
  end

  def view_template
    div(class: PREVIEW_CLASS) do
      p(class: PREVIEW_LABEL_CLASS) { PREVIEW_LABEL }
      div(class: PREVIEW_PANEL_CLASS, data: panel_data) do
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

  private

  def panel_data
    return {} unless @live

    { "color-swatch-target": "preview", preview_bg: preview_bg, preview_accent: @branding.accent_hex }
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

  def preview_bg = @branding.background_hex.presence || "none"
end
