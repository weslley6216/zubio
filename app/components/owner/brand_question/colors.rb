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

  ROOT_CLASS = "flex flex-grow flex-col leading-[normal]".freeze
  HEADING_BLOCK_CLASS = "flex flex-col gap-2 journey:gap-4".freeze
  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink journey:text-[36px] journey:tracking-[-0.025em]".freeze
  SUBTITLE_CLASS = "text-[14px] leading-[1.5] text-ink-muted journey:text-[16px]".freeze
  COMBOS_BLOCK_CLASS = "flex flex-col gap-3.5 pb-1 journey:gap-4 journey:pb-0".freeze
  REVEAL_BUTTON_CLASS = "flex min-h-11 items-center justify-center rounded-xl border-[1.5px] border-line-strong text-[14px] font-extrabold text-ink journey:min-h-12 journey:text-[15px]".freeze
  GROUP_CARD_CLASS = "rounded-2xl border border-line bg-surface p-4 in-data-panel:rounded-none in-data-panel:border-0 in-data-panel:p-0".freeze
  DETAIL_WRAPPER_CLASS = "hidden".freeze
  DETAIL_GROUP_CLASS = "flex flex-col gap-3.5 journey:gap-4".freeze
  TABS_CLASS = "flex gap-1.5 rounded-xl border border-line bg-surface p-1 journey:hidden customizing:hidden".freeze
  TAB_BUTTON_CLASS = "min-h-11 flex-1 rounded-[9px] text-[14px] font-extrabold text-ink-muted aria-pressed:bg-ink aria-pressed:text-surface".freeze
  HIDE_WHILE_CUSTOMIZING_CLASS = "customizing:hidden".freeze

  def initialize(tenant:, branding:, suggest_combos: false, one_at_a_time: false)
    @tenant = tenant
    @branding = branding
    @suggest_combos = suggest_combos
    @one_at_a_time = one_at_a_time
  end

  def view_template
    div(class: ROOT_CLASS, data: { controller: "color-swatch",
      action: "turbo:frame-load->color-swatch#arrive turbo:before-frame-render->color-swatch#preloadSwatches" }) do
      render Components::Owner::Onboarding::Split.new(preview: live_preview, preview_on_phone: true) do
        div(class: [ HEADING_BLOCK_CLASS, HIDE_WHILE_CUSTOMIZING_CLASS ]) do
          h1(id: HEADING_ID, class: TITLE_CLASS) { TITLE }
          render_subtitle
        end
        render_customize_titles if @one_at_a_time
        render_combos_block if @suggest_combos
        render_detail_groups(hidden: @suggest_combos)
      end
    end
  end

  private

  def live_preview = Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding, live: true)

  def render_customize_titles
    { background_hex: BACKGROUND_LABEL, accent_hex: ACCENT_LABEL }.each do |attribute, label|
      h1(class: [ TITLE_CLASS, "journey:hidden" ], hidden: true, data: { customize_title: attribute.to_s }) do
        I18n.t("owner.brand_question.colors.customize_title", color: label.downcase)
      end
    end
  end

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
      @one_at_a_time ? render_tabbed_groups : render_stacked_groups
    end
  end

  def render_stacked_groups
    div(class: DETAIL_GROUP_CLASS) do
      render_group(:background_hex, BACKGROUND_LABEL, BACKGROUND_HINT, @branding.background_hex, fallback: Branding::Palette::STARTING.fetch(:background_hex))
      render_group(:accent_hex, ACCENT_LABEL, ACCENT_HINT, @branding.accent_hex, fallback: Branding::Palette::STARTING.fetch(:accent_hex))
    end
  end

  def render_tabbed_groups
    div(class: DETAIL_GROUP_CLASS) do
      render_tabs_bar
      render_tab_group(:background_hex, BACKGROUND_LABEL, BACKGROUND_HINT, @branding.background_hex, fallback: Branding::Palette::STARTING.fetch(:background_hex), active: true)
      render_tab_group(:accent_hex, ACCENT_LABEL, ACCENT_HINT, @branding.accent_hex, fallback: Branding::Palette::STARTING.fetch(:accent_hex), active: false)
    end
  end

  def render_tabs_bar
    div(class: TABS_CLASS, data: { color_tabs: true }) do
      render_tab_button(:background_hex, BACKGROUND_LABEL, active: true)
      render_tab_button(:accent_hex, ACCENT_LABEL, active: false)
    end
  end

  def render_tab_button(attribute, label, active:)
    button(type: "button", class: TAB_BUTTON_CLASS, aria_pressed: active.to_s,
      data: { color_tab_button: attribute.to_s, action: "click->color-swatch#switchTab" }) { label }
  end

  def render_tab_group(attribute, label, hint, selected, fallback:, active:)
    classes = [ "journey:block" ]
    classes << "hidden" unless active

    div(class: classes.join(" "), data: { color_tab: attribute.to_s }) do
      render_group(attribute, label, hint, selected, fallback: fallback)
    end
  end

  def render_group(attribute, label, hint, selected, fallback:)
    div(class: GROUP_CARD_CLASS, data: { action: "change->color-swatch#choose" }) do
      render Components::Form::ColorSwatches.new(label: label, hint: hint, attribute: attribute, selected: selected, fallback: fallback,
        background: attribute == :accent_hex ? @branding.background_hex : nil, one_at_a_time: @one_at_a_time)
      render Components::Form::Errors.new(messages: @branding.errors[attribute])
    end
  end
end
