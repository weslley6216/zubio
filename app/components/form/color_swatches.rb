class Components::Form::ColorSwatches < Components::Base
  include Components::Form::Styles

  CODE_LABEL = "Código hexadecimal da cor".freeze
  CUSTOM_SUMMARY = "+".freeze
  MORE_LABEL = "Mais cores".freeze
  CUSTOMIZE_LABEL = "Personalizar".freeze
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
  PANEL_CLASS = "mt-3 hidden w-full flex-col gap-3 group-has-[input[value='custom']:checked]:flex".freeze
  ERROR_CLASS = "mt-1 text-sm text-danger".freeze
  COR_LABEL = "Cor".freeze
  COR_HINT = "A que mais combina com a sua marca".freeze
  TOM_LABEL = "Tom".freeze
  TOM_HINT = "Mais claro ou mais escuro".freeze
  STEP_HEADER_CLASS = "flex flex-col gap-0.5".freeze
  CODE_ROW_CLASS = "-mt-1 flex-1".freeze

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
    return render_accent_suggestions if @attribute == :accent_hex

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
      input(type: "radio", name: field_name, value: hex, checked: checked_option?(hex), class: "peer sr-only", aria_label: hex)
      span(class: @role == :panel ? PANEL_SWATCH_CLASS : SWATCH_CLASS, data: { swatch: hex })
    end
  end

  def checked_option?(hex)
    return hex == selected_in_use if @one_at_a_time

    !custom? && hex == selected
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
        render Components::ColorChip.new(attribute: @attribute, size: :small, data: { custom_chip: true }, hidden: !custom?)
        span { CUSTOMIZE_LABEL }
      end
    end
  end

  def render_custom_panel
    div(class: PANEL_CLASS, data: { custom: true }) do
      render_cor_row
      render_tones_frame
      render_code_row
    end
  end

  def render_cor_row
    render_step_header(COR_LABEL, COR_HINT)
    div(class: TOUCH_ROW_CLASS) do
      Branding::Tones::HUES.zip(Branding::Palette.cor_hues) { |hue, hex| render_cor_option(hue, hex) }
      render_cor_option(Branding::Tones::NEUTRAL, Branding::Palette::NEUTRAL_SWATCH)
    end
  end

  def render_step_header(label, hint)
    div(class: STEP_HEADER_CLASS) do
      span(class: LABEL_CLASS) { label }
      span(class: HINT_CLASS) { hint }
    end
  end

  def render_cor_option(hue, swatch_hex)
    label(class: ROW_OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: "hue-#{@role}", value: hue, checked: hue == board.active_hue, class: "peer sr-only", aria_label: swatch_hex,
        data: { action: "change->color-swatch#chooseHue" })
      span(class: SWATCH_CLASS, data: { swatch: swatch_hex })
    end
  end

  def render_code_row
    div(class: CODE_ROW_CLASS) do
      input(type: "text", name: custom_field_name, value: resolved, class: CONTROL, aria_label: CODE_LABEL,
        data: { code: true, action: "input->color-swatch#syncFromText" })
      p(id: error_id, class: ERROR_CLASS, hidden: true, role: "alert", data: { color_error: true }) { INVALID_HEX_MESSAGE }
    end
  end

  def render_tones_frame
    render_step_header(TOM_LABEL, TOM_HINT)
    render Components::Form::ColorTones.new(role: @role, background: @background, board: board)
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

  def selected_in_use = normalized(@selected).presence

  def resolved = normalized(@selected) || normalized(@fallback) || Branding::DEFAULT_ACCENT

  def custom?
    return false if @one_at_a_time

    normalized(@selected).present? && !suggestions.include?(normalized(@selected))
  end

  def tones = @tones ||= Branding::Tones.new(role: @role, background: @background)

  def board = @board ||= tones.board(resolved, adjust: false)
end
