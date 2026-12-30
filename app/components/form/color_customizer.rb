class Components::Form::ColorCustomizer < Components::Base
  include Components::Form::Styles

  CODE_LABEL = "Código hexadecimal da cor".freeze
  INVALID_HEX_MESSAGE = "não é uma cor válida".freeze
  COR_LABEL = "Cor".freeze
  COR_HINT = "A que mais combina com a sua marca".freeze
  TOM_LABEL = "Tom".freeze
  TOM_HINT = "Mais claro ou mais escuro".freeze

  ROW_OPTION_CLASS = "block".freeze
  STEP_HEADER_CLASS = "flex flex-col gap-0.5".freeze
  CODE_ROW_CLASS = "-mt-1 flex-1".freeze
  ERROR_CLASS = "mt-1 text-sm text-danger".freeze

  def initialize(attribute:, role:, background:, board:, resolved:)
    @attribute = attribute
    @role = role
    @background = background
    @board = board
    @resolved = resolved
  end

  def view_template
    render_cor_row
    render_tones_frame
    render_code_row
  end

  private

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
      input(type: "radio", name: "hue-#{@role}", value: hue, checked: hue == @board.active_hue, class: "peer sr-only", aria_label: swatch_hex,
        data: { action: "change->color-swatch#chooseHue" })
      span(class: SWATCH_CLASS, data: { swatch: swatch_hex })
    end
  end

  def render_code_row
    div(class: CODE_ROW_CLASS) do
      input(type: "text", name: custom_field_name, value: @resolved, class: CONTROL, aria_label: CODE_LABEL,
        data: { code: true, action: "input->color-swatch#syncFromText" })
      p(id: error_id, class: ERROR_CLASS, hidden: true, role: "alert", data: { color_error: true }) { INVALID_HEX_MESSAGE }
    end
  end

  def render_tones_frame
    render_step_header(TOM_LABEL, TOM_HINT)
    render Components::Form::ColorTones.new(role: @role, background: @background, board: @board)
  end

  def error_id = "#{@attribute}-color-error"

  def custom_field_name = "branding[#{@attribute}_custom]"
end
