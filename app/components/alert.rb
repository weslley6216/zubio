class Components::Alert < Components::Base
  TONES = {
    success: { outline: "border-success", color: "text-success", icon: :circle_check },
    danger: { outline: "border-danger", color: "text-danger", icon: :circle_alert }
  }.freeze
  VARIANTS = {
    compact: {
      frame: "flex items-start gap-2 rounded-md border bg-surface px-4 py-2 text-sm text-ink",
      icon: "h-4 w-4 flex-none",
      stroke_width: "2"
    },
    card: {
      frame: "flex items-start gap-2.5 rounded-xl border-[1.5px] bg-surface px-3.5 py-3 text-[13px] leading-[1.5] text-ink",
      icon: "mt-px h-[18px] w-[18px] flex-none",
      stroke_width: "2.2"
    }
  }.freeze

  def initialize(text: nil, tone:, variant: :compact)
    @text = text
    @tone = tone
    @variant = variant
  end

  def view_template(&block)
    tone = TONES.fetch(@tone)
    variant = VARIANTS.fetch(@variant)

    div(class: "#{variant.fetch(:frame)} #{tone.fetch(:outline)}", data: { alert: true }) do
      render Components::Icon.new(tone.fetch(:icon), stroke_width: variant.fetch(:stroke_width), class: "#{variant.fetch(:icon)} #{tone.fetch(:color)}")
      block ? yield : span { @text }
    end
  end
end
