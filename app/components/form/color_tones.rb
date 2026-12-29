class Components::Form::ColorTones < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag
  include Components::Form::Styles

  ADVICE_MESSAGE = "Ajustamos os tons para aparecerem bem neste fundo.".freeze
  ROW_CLASS = "flex flex-wrap gap-2.5".freeze
  OPTION_CLASS = "block".freeze
  ADVICE_CLASS = "text-[12px] text-ink-muted".freeze

  def initialize(role:, background:, board:, advise: board.advise?)
    @role = role
    @background = background
    @board = board
    @advise = advise
  end

  def view_template
    turbo_frame_tag(frame_id, data: { current_step: @board.current_step }) do
      link(rel: "stylesheet", href: swatch_stylesheet_path(role: @role, bg: @background.presence, hex: @board.selected))
      @board.sets.each { |hue, tones| render_group(hue, tones) }
      p(class: ADVICE_CLASS, data: { tone_advice: true }) { ADVICE_MESSAGE } if @advise
    end
  end

  private

  def frame_id = "tones-#{@role}"

  def render_group(hue, tones)
    div(class: ROW_CLASS, data: { tone_group: hue }, hidden: hue != @board.active_hue) do
      tones.each { |hex, step| render_tone(hex, step) }
    end
  end

  def render_tone(hex, step)
    label(class: OPTION_CLASS, data: { row_option: true }) do
      input(type: "radio", name: "tone-#{@role}", value: hex, checked: hex == @board.selected, class: "peer sr-only", aria_label: hex,
        data: { tone: hex, step: step })
      span(class: SWATCH_CLASS, data: { swatch: hex })
    end
  end
end
