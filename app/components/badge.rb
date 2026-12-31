class Components::Badge < Components::Base
  TONES = {
    muted: "bg-surface-3 text-ink-muted",
    neutral: "border border-line bg-surface-2 text-ink-muted",
    success: "bg-success-soft text-success",
    danger: "bg-danger-soft text-danger"
  }.freeze

  SIZES = {
    regular: "px-3 py-1 text-xs font-bold tracking-wide",
    compact: "px-2 py-[3px] text-[10px] leading-[normal] font-extrabold tracking-[0.04em]"
  }.freeze

  BASE_CLASS = "justify-self-start rounded-full uppercase".freeze

  def initialize(text:, tone:, size: :regular)
    @text = text
    @tone = tone
    @size = size
  end

  def view_template
    span(class: "#{BASE_CLASS} #{SIZES.fetch(@size)} #{TONES.fetch(@tone)}") { @text }
  end
end
