class Components::ThemeToggle < Components::Base
  LABEL = "Trocar o tema".freeze

  TONES = {
    surface: "border-line bg-surface hover:bg-surface-2 text-ink",
    panel: "border-(--panel-control-line) bg-transparent text-(--on-panel-bar) focus-visible:outline-(--on-panel-bar)"
  }.freeze

  def initialize(hidden_on_phone:, tone: :surface)
    @hidden_on_phone = hidden_on_phone
    @tone = tone
  end

  def view_template
    button(
      type: "button",
      class: "#{@hidden_on_phone ? "hidden sm:grid" : "grid"} h-11 w-11 cursor-pointer place-items-center rounded-lg border #{TONES.fetch(@tone)}",
      title: LABEL,
      aria_label: LABEL,
      data: { action: "theme#toggle" }
    ) { render Components::ContrastMark.new }
  end
end
