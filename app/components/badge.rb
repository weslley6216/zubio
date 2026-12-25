class Components::Badge < Components::Base
  TONES = {
    accent: "bg-secondary-soft text-secondary-soft-ink",
    muted: "bg-surface-3 text-ink-muted",
    neutral: "border border-line bg-surface-2 text-ink-muted",
    brand: "bg-(--theme-accent-soft) text-(--theme-accent-ink)",
    success: "bg-success-soft text-success",
    danger: "bg-danger-soft text-danger"
  }.freeze

  BASE_CLASS = "justify-self-start rounded-full px-3 py-1 text-xs font-bold uppercase tracking-wide".freeze

  def initialize(text:, tone:)
    @text = text
    @tone = tone
  end

  def view_template
    span(class: "#{BASE_CLASS} #{TONES.fetch(@tone)}") { @text }
  end
end
