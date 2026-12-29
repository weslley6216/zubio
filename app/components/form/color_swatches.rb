class Components::Form::ColorSwatches < Components::Base
  include Components::Form::Styles

  CUSTOM_SUMMARY = "+".freeze
  MORE_LABEL = "Mais cores".freeze
  CUSTOMIZE_LABEL = "Personalizar".freeze
  INVALID_HEX_MESSAGE = Components::Form::ColorCustomizer::INVALID_HEX_MESSAGE
  COR_LABEL = Components::Form::ColorCustomizer::COR_LABEL
  TOM_LABEL = Components::Form::ColorCustomizer::TOM_LABEL

  FIELDSET_CLASS = "flex min-w-0 flex-col gap-2.5".freeze
  LEGEND_CLASS = "mb-2.5 flex w-full flex-col gap-0.5".freeze
  ROW_CLASS = "flex flex-wrap gap-x-[8.8px] gap-y-2.5 min-[400px]:gap-x-2.5 journey:gap-x-[9px]".freeze
  ROW_OPTION_CLASS = "block".freeze
  CUSTOM_CLASS = "grid h-11 w-11 journey:h-14 journey:w-14 place-items-center rounded-xl border-[1.5px] border-dashed border-ink-subtle text-[20px] text-ink-muted".freeze
  PANEL_SWATCH_CLASS = "block h-11 w-11 rounded-xl shadow-[inset_0_0_0_1px_rgba(14,26,36,0.12)] peer-checked:outline-3 peer-checked:outline-offset-3 peer-checked:outline-ink".freeze
  CUSTOM_ICON_CLASS = "h-[18px] w-[18px]".freeze
  CUSTOMIZE_OPTION_CLASS = "block".freeze
  CUSTOMIZE_CLASS = "flex h-11 items-center justify-center gap-1.5 rounded-xl border border-dashed border-line-strong bg-surface px-2 text-xs font-bold text-ink-muted peer-checked:border-solid peer-checked:text-ink peer-checked:ring-2 peer-checked:ring-offset-2 peer-checked:ring-offset-canvas peer-checked:ring-ink".freeze
  CUSTOMIZE_BUTTON_CLASS = "flex min-h-[46px] w-full items-center justify-center rounded-xl border-[1.5px] border-line-strong text-[14px] leading-[normal] font-extrabold text-ink journey:hidden customizing:hidden".freeze
  DESKTOP_ONLY_OPTION_CLASS = "hidden journey:block".freeze
  PHONE_HIDDEN_LABEL_CLASS = "hidden journey:inline".freeze
  HIDE_WHILE_CUSTOMIZING_CLASS = "customizing:hidden".freeze
  PANEL_CUSTOMIZING_CLASS = "customizing:mt-0".freeze
  DISCLOSURE_CLASS = "hidden group-has-[[data-more-toggle]:checked]:block group-has-[input[value='custom']:checked]:block".freeze
  PANEL_CLASS = "mt-3 hidden w-full flex-col gap-3 group-has-[input[value='custom']:checked]:flex".freeze

  def initialize(label:, hint:, attribute:, selected:, fallback: Branding::DEFAULT_ACCENT, background: nil, role: attribute, label_class: LABEL_CLASS,
    one_at_a_time: false)
    @label = label
    @hint = hint
    @attribute = attribute
    @selected = selected
    @fallback = fallback
    @background = background
    @role = role
    @label_class = label_class
    @one_at_a_time = one_at_a_time
  end

  def view_template
    fieldset(aria_label: @label, class: FIELDSET_CLASS) do
      legend(class: [ LEGEND_CLASS, (HIDE_WHILE_CUSTOMIZING_CLASS if @one_at_a_time) ]) do
        span(class: [ @label_class, (PHONE_HIDDEN_LABEL_CLASS if @one_at_a_time) ]) { @label }
        span(class: HINT_CLASS) { @hint } if @hint.present?
      end
      div(class: "group contents") do
        div(class: [ ROW_CLASS, (HIDE_WHILE_CUSTOMIZING_CLASS if @one_at_a_time) ], data: { swatch_row: true }) do
          render_suggestions
          render_more_toggle
        end
        render_disclosure
      end
    end
  end

  private

  def render_suggestions
    return render_accent_suggestions if @attribute == :accent_hex

    link(rel: "stylesheet", href: swatch_stylesheet_path(colors: Branding::SwatchSheet.param([ selected_in_use ]))) if in_use_off_suggestions?
    prepended_suggestions.each { |hex| render_row_option(hex) }
  end

  def render_accent_suggestions
    render Components::Form::AccentSwatches.new(tones: suggestions, selected: @one_at_a_time ? selected_in_use : (custom? ? nil : selected),
      in_use: @one_at_a_time ? resolved : nil)
  end

  def prepended_suggestions
    return suggestions unless @one_at_a_time && selected_in_use.present?

    [ selected_in_use ] + (suggestions - [ selected_in_use ])
  end

  def render_row_option(hex)
    label(class: ROW_OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: field_name, value: hex, checked: checked_option?(hex), class: "peer sr-only", aria_label: hex,
        data: { in_use: suggestions.exclude?(hex) })
      span(class: @role == :panel ? PANEL_SWATCH_CLASS : SWATCH_CLASS, data: { swatch: hex })
    end
  end

  def checked_option?(hex)
    return hex == selected_in_use if @one_at_a_time

    !custom? && hex == selected
  end

  def render_more_toggle
    label(class: @one_at_a_time ? DESKTOP_ONLY_OPTION_CLASS : ROW_OPTION_CLASS, data: { row_option: true }) do
      input(type: "checkbox", checked: custom?, class: "peer sr-only", aria_label: "#{MORE_LABEL} (#{CUSTOM_SUMMARY})",
        data: { more_toggle: true })
      span(class: CUSTOM_CLASS) { render_custom_mark }
    end
  end

  def render_custom_mark
    return plain(CUSTOM_SUMMARY) unless @role == :panel

    render Components::Icon.new(:plus, stroke_width: "2.4", class: CUSTOM_ICON_CLASS)
  end

  def render_disclosure
    render_customize_button if @one_at_a_time

    div(class: DISCLOSURE_CLASS) do
      render_customize_option
      render_custom_panel
    end
  end

  def render_customize_option
    label(class: @one_at_a_time ? DESKTOP_ONLY_OPTION_CLASS : CUSTOMIZE_OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: field_name, value: Branding::CUSTOM_COLOR_CHOICE, checked: custom?, class: "peer sr-only",
        aria_label: "#{@label}: #{CUSTOMIZE_LABEL}")
      span(class: CUSTOMIZE_CLASS) do
        render Components::ColorChip.new(attribute: @attribute, size: :small, data: { custom_chip: true }, hidden: !custom?)
        span { CUSTOMIZE_LABEL }
      end
    end
  end

  def render_custom_panel
    div(class: [ PANEL_CLASS, (PANEL_CUSTOMIZING_CLASS if @one_at_a_time) ], data: { custom: true }) do
      render Components::Form::ColorCustomizer.new(attribute: @attribute, role: @role, background: @background, board: board, resolved: resolved)
    end
  end

  def render_customize_button
    button(type: "button", class: CUSTOMIZE_BUTTON_CLASS, data: { customize_open: true, action: "color-swatch#openCustomizer" }) { CUSTOMIZE_LABEL }
  end

  def suggestions
    return Branding::Palette.accent_suggestions(background: @background) if @attribute == :accent_hex && @background.present?

    Branding::Palette::SUGGESTIONS.fetch(@attribute)
  end

  def field_name = "branding[#{@attribute}]"

  def normalized(value) = value.presence&.upcase

  def selected = normalized(@selected).to_s

  def selected_in_use = normalized(@selected).presence

  def resolved = normalized(@selected) || normalized(@fallback) || Branding::DEFAULT_ACCENT

  def in_use_off_suggestions? = @one_at_a_time && selected_in_use.present? && suggestions.exclude?(selected_in_use)

  def custom?
    return false if @one_at_a_time

    normalized(@selected).present? && !suggestions.include?(normalized(@selected))
  end

  def tones = @tones ||= Branding::Tones.new(role: @role, background: @background)

  def board = @board ||= tones.board(resolved, adjust: false)
end
