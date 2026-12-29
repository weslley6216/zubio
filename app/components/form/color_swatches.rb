class Components::Form::ColorSwatches < Components::Base
  include Components::Form::Styles

  CODE_LABEL = "Código hexadecimal da cor".freeze
  CUSTOM_SUMMARY = "+".freeze
  MORE_LABEL = "Mais cores".freeze
  CUSTOMIZE_LABEL = "Personalizar".freeze
  NEUTRAL_LABEL = "Neutro".freeze
  HUE_LABEL = "Matiz".freeze
  INVALID_HEX_MESSAGE = "não é uma cor válida".freeze

  FIELDSET_CLASS = "flex min-w-0 flex-col gap-2.5".freeze
  LEGEND_CLASS = "mb-2.5 flex w-full flex-col gap-0.5".freeze
  LABEL_CLASS = "text-[14px] font-extrabold text-ink".freeze
  HINT_CLASS = "text-[12px] text-ink-muted".freeze
  ROW_CLASS = "flex flex-wrap gap-x-[8.8px] gap-y-2.5 min-[400px]:gap-x-2.5 journey:gap-x-[9px]".freeze
  ROW_OPTION_CLASS = "block".freeze
  CUSTOM_CLASS = "grid h-11 w-11 journey:h-14 journey:w-14 place-items-center rounded-xl border-[1.5px] border-dashed border-ink-subtle text-[20px] text-ink-muted".freeze
  PANEL_SWATCH_CLASS = "block h-11 w-11 rounded-xl shadow-[inset_0_0_0_1px_rgba(14,26,36,0.12)] peer-checked:outline-3 peer-checked:outline-offset-3 peer-checked:outline-ink".freeze
  CUSTOM_ICON_CLASS = "h-[18px] w-[18px]".freeze
  CUSTOMIZE_OPTION_CLASS = "block".freeze
  CUSTOMIZE_CLASS = "flex h-11 items-center justify-center gap-1.5 rounded-xl border border-dashed border-line-strong bg-surface px-2 text-xs font-bold text-ink-muted peer-checked:border-solid peer-checked:text-ink peer-checked:ring-2 peer-checked:ring-offset-2 peer-checked:ring-offset-canvas peer-checked:ring-ink".freeze
  DISCLOSURE_CLASS = "hidden group-has-[[data-more-toggle]:checked]:block group-has-[input[value='custom']:checked]:block".freeze
  PANEL_CLASS = "mt-2 hidden w-full flex-col gap-2 group-has-[input[value='custom']:checked]:flex".freeze
  ERROR_CLASS = "mt-1 text-sm text-danger".freeze
  HUE_ROW_CLASS = "flex items-center gap-2".freeze
  HUE_RANGE_CLASS = "h-11 min-w-0 flex-1 cursor-pointer appearance-none bg-transparent " \
    "[&::-webkit-slider-runnable-track]:h-2 [&::-webkit-slider-runnable-track]:rounded-full [&::-webkit-slider-runnable-track]:bg-[linear-gradient(to_right,red,yellow,lime,cyan,blue,magenta,red)] " \
    "[&::-moz-range-track]:h-2 [&::-moz-range-track]:rounded-full [&::-moz-range-track]:bg-[linear-gradient(to_right,red,yellow,lime,cyan,blue,magenta,red)]".freeze
  NEUTRAL_BUTTON_CLASS = "h-11 min-w-11 shrink-0 px-2 text-xs font-bold text-ink-muted".freeze

  def initialize(label:, hint:, attribute:, selected:, fallback: Branding::DEFAULT_ACCENT, background: nil, role: attribute, label_class: LABEL_CLASS)
    @label = label
    @hint = hint
    @attribute = attribute
    @selected = selected
    @fallback = fallback
    @background = background
    @role = role
    @label_class = label_class
  end

  def view_template
    fieldset(aria_label: @label, class: FIELDSET_CLASS) do
      legend(class: LEGEND_CLASS) do
        span(class: @label_class) { @label }
        span(class: HINT_CLASS) { @hint } if @hint.present?
      end
      div(class: "group contents") do
        div(class: ROW_CLASS, data: { swatch_row: true }) do
          render_suggestions
          render_more_toggle
        end
        render_disclosure
      end
    end
  end

  private

  def render_suggestions
    return render Components::Form::AccentSwatches.new(tones: suggestions, selected: custom? ? nil : selected) if @attribute == :accent_hex

    suggestions.each { |hex| render_row_option(hex) }
  end

  def render_row_option(hex)
    label(class: ROW_OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: field_name, value: hex, checked: !custom? && hex == selected, class: "peer sr-only", aria_label: hex)
      span(class: @role == :panel ? PANEL_SWATCH_CLASS : SWATCH_CLASS, data: { swatch: hex })
    end
  end

  def render_more_toggle
    label(class: ROW_OPTION_CLASS, data: { row_option: true }) do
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
    div(class: DISCLOSURE_CLASS) do
      render_customize_option
      render_custom_panel
    end
  end

  def render_customize_option
    label(class: CUSTOMIZE_OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: field_name, value: Branding::CUSTOM_COLOR_CHOICE, checked: custom?, class: "peer sr-only",
        aria_label: "#{@label}: #{CUSTOMIZE_LABEL}")
      span(class: CUSTOMIZE_CLASS) do
        render Components::ColorChip.new(attribute: @attribute, size: :small) if custom?
        span { CUSTOMIZE_LABEL }
      end
    end
  end

  def render_custom_panel
    div(class: PANEL_CLASS, data: { custom: true }) do
      render_hue_row
      render_code_row
      render_tones_frame
    end
  end

  def render_hue_row
    div(class: HUE_ROW_CLASS) do
      input(type: "range", min: 0, max: 359, value: hue_value, class: HUE_RANGE_CLASS, aria_label: HUE_LABEL,
        data: { hue: true, action: "input->color-swatch#dragHue" })
      button(type: "button", class: NEUTRAL_BUTTON_CLASS, data: { neutral_point: true, action: "click->color-swatch#chooseNeutral" }) { NEUTRAL_LABEL }
    end
  end

  def render_code_row
    div(class: "flex-1") do
      input(type: "text", name: custom_field_name, value: resolved, class: CONTROL, aria_label: CODE_LABEL,
        data: { code: true, action: "input->color-swatch#syncFromText" })
      p(id: error_id, class: ERROR_CLASS, hidden: true, role: "alert", data: { color_error: true }) { INVALID_HEX_MESSAGE }
    end
  end

  def render_tones_frame
    render Components::Form::ColorTones.new(role: @role, tones: initial_tones, selected: initial_selected, advise: false)
  end

  def error_id = "#{@attribute}-color-error"

  def suggestions
    return Branding::Palette.accent_suggestions(background: @background) if @attribute == :accent_hex && @background.present?

    Branding::Palette::SUGGESTIONS.fetch(@attribute)
  end

  def field_name = "branding[#{@attribute}]"

  def custom_field_name = "branding[#{@attribute}_custom]"

  def normalized(value) = value.presence&.upcase

  def selected = normalized(@selected).to_s

  def resolved = normalized(@selected) || normalized(@fallback) || Branding::DEFAULT_ACCENT

  def custom? = normalized(@selected).present? && !suggestions.include?(normalized(@selected))

  def hex?(value) = value.to_s.match?(Branding::ColorScale::HEX)

  def tones = @tones ||= Branding::Tones.new(role: @role, background: @background)

  def hue_source = hex?(resolved) ? resolved : normalized(@fallback) || Branding::DEFAULT_ACCENT

  def hue_or_neutral = @hue_or_neutral ||= Branding::Tones.hue_of(hue_source)

  def hue_value = hue_or_neutral == Branding::Tones::NEUTRAL ? 0 : hue_or_neutral

  def initial_tones = tones.options(hue_or_neutral)

  def initial_selected
    resolved if hex?(resolved) && tones.valid?(resolved)
  end
end
