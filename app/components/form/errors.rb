class Components::Form::Errors < Components::Base
  BASE = "flex items-center gap-1.5 text-[13px] font-bold leading-[1.4]".freeze
  SPACING = "mt-[7px]".freeze
  STACKED_SPACING = "mt-px".freeze
  TONES = { danger: "text-danger", on_card: "text-(--theme-danger-on-card)" }.freeze
  ICON_CLASS = "h-4 w-4 flex-none".freeze
  LINE_CLASS = "text-[13px] font-bold leading-[1.4] text-danger".freeze

  def initialize(messages:, id: nil, tone: :danger, stacked: false, class_name: nil)
    @messages = messages
    @id = id
    @tone = tone
    @stacked = stacked
    @class_name = class_name
  end

  def view_template
    return if @messages.empty?

    p(id: @id, class: @class_name || default_class) do
      render Components::Icon.new(:circle_alert, stroke_width: "2.2", class: ICON_CLASS)
      plain @messages.join(", ")
    end
  end

  private

  def default_class = "#{@stacked ? STACKED_SPACING : SPACING} #{BASE} #{TONES.fetch(@tone)}"
end
