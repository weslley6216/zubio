class Components::Form::AccentSwatches < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag
  include Components::Form::Styles

  FRAME_ID = "accent-swatches".freeze
  OPTION_CLASS = "block".freeze
  FIELD_NAME = "branding[accent_hex]".freeze
  ADVICE_CLASS = "order-last basis-full text-[12px] font-semibold text-ink-muted journey:text-[14px]".freeze
  ADVICE_MESSAGE = "Ajustamos os tons para aparecerem bem neste fundo.".freeze

  def initialize(tones:, selected:, advise: false, in_use: nil, background: nil, choice: nil)
    @tones = tones
    @selected = selected&.upcase
    @advise = advise
    @in_use = in_use&.upcase
    @background = background&.upcase
    @choice = choice&.upcase
  end

  def view_template
    turbo_frame_tag(FRAME_ID, class: "contents") do
      link(rel: "stylesheet", href: swatch_stylesheet_path(colors: Branding::SwatchSheet.param(effective_tones)),
        data: { background: @background, choice: @choice })
      effective_tones.each { |hex| render_option(hex, accent_for(hex)) }
      p(class: ADVICE_CLASS, data: { accent_advice: true }) { ADVICE_MESSAGE } if @advise
    end
  end

  private

  def effective_tones
    return @tones if @in_use.blank?

    [ @in_use ] + (@tones - [ @in_use ])
  end

  def accent_for(hex)
    index = @tones.index(hex)
    index && Branding::Palette::ACCENTS[index]
  end

  def render_option(hex, accent)
    label(class: OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: FIELD_NAME, value: hex, checked: hex == @selected, class: "peer sr-only", aria_label: hex,
        data: { accent: accent, in_use: @tones.exclude?(hex) })
      span(class: SWATCH_CLASS, data: { swatch: hex })
    end
  end
end
