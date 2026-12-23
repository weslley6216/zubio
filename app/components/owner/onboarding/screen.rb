class Components::Owner::Onboarding::Screen < Components::Base
  BACK_LABEL = "Voltar".freeze
  HEADER_CLASS = "flex items-center gap-3.5 px-6 pt-5 pb-3.5".freeze
  BACK_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-full border border-line bg-surface".freeze
  BACK_ICON_CLASS = "h-5 w-5 text-ink".freeze
  GROUP_CLASS = "flex-grow text-[14px] leading-[normal] font-bold text-ink-muted".freeze
  COUNTER_CLASS = "text-[13px] leading-[normal] font-bold text-ink-subtle".freeze

  BAR_CLASS = "flex gap-1.5 px-6".freeze
  SEGMENT_CLASS = "h-[5px] flex-grow rounded-full".freeze
  SEGMENT_FILLED_CLASS = "bg-(--theme-accent)".freeze
  SEGMENT_PLATFORM_CLASS = "bg-zubio".freeze
  SEGMENT_EMPTY_CLASS = "bg-line".freeze

  BODY_CLASS = "flex flex-grow flex-col gap-3.5 overflow-y-auto".freeze

  GUTTERS = {
    regular: { bar: "pb-6", body: "px-6", footer: "px-6 pt-3 pb-5" },
    journey: { bar: "pb-[22px]", body: "px-6", footer: "px-6 pt-4 pb-6" }
  }.freeze
  JOURNEY_PRIMARY_CLASS = "min-h-12.5 w-full rounded-xl bg-(--theme-accent) text-[16px] leading-[normal] font-extrabold text-(--theme-on-accent)".freeze
  PRIMARY_CLASS = "min-h-13 w-full rounded-xl bg-(--theme-accent) text-base font-extrabold text-(--theme-on-accent)".freeze
  PLATFORM_PRIMARY_CLASS = "min-h-12.5 w-full rounded-xl bg-zubio text-[16px] leading-[normal] font-extrabold text-on-zubio".freeze
  SECONDARY_CLASS = "mt-2 min-h-11 w-full bg-none text-sm font-bold text-ink-muted".freeze

  def initialize(section:, group:, position:, primary:, total: 5, submit: false, secondary: nil, secondary_class: nil, count: false, hidden: false, platform_primary: false, platform_bar: false, gutter: :regular)
    @section = section
    @group = group
    @position = position
    @total = total
    @primary = primary
    @submit = submit
    @secondary = secondary
    @secondary_class = secondary_class
    @count = count
    @hidden = hidden
    @platform_primary = platform_primary
    @platform_bar = platform_bar
    @journey = gutter == :journey
    @gutter = GUTTERS.fetch(gutter)
  end

  def view_template
    section(class: "group/screen flex min-h-0 flex-grow flex-col", hidden: @hidden, data: section_data) do
      render_header
      render_bar
      div(class: "#{BODY_CLASS} #{@gutter.fetch(:body)}") { yield }
      render_footer
    end
  end

  private

  def section_data
    { onboarding_target: "section", onboarding_section: @section, onboarding_ink: true }
  end

  def render_header
    div(class: HEADER_CLASS) do
      button(type: "button", class: BACK_CLASS, aria_label: BACK_LABEL, data: { onboarding_target: "back", action: "onboarding#back" }) { render_back_icon }
      span(class: GROUP_CLASS) { @group }
      span(class: COUNTER_CLASS) { "#{@position} de #{@total}" }
    end
  end

  def render_back_icon
    render Components::Icon.new(:chevron_left, stroke_width: "2.2", class: BACK_ICON_CLASS)
  end

  def render_bar
    div(class: "#{BAR_CLASS} #{@gutter.fetch(:bar)}", data: { progress_bar: true }) do
      @total.times { |index| div(class: "#{SEGMENT_CLASS} #{index < @position ? segment_filled_class : SEGMENT_EMPTY_CLASS}") }
    end
  end

  def segment_filled_class
    @platform_bar ? SEGMENT_PLATFORM_CLASS : SEGMENT_FILLED_CLASS
  end

  def render_footer
    div(class: @gutter.fetch(:footer)) do
      render_primary
      button(type: "button", class: [ SECONDARY_CLASS, @secondary_class ], data: { action: "onboarding#next" }) { @secondary } if @secondary
    end
  end

  def render_primary
    if @submit
      button(type: "submit", class: JOURNEY_PRIMARY_CLASS, data: { submit_lock_target: "button" }) { @primary }
    else
      button(type: "button", class: primary_class, data: primary_data) { @primary }
    end
  end

  def primary_class
    return PLATFORM_PRIMARY_CLASS if @platform_primary

    @journey ? JOURNEY_PRIMARY_CLASS : PRIMARY_CLASS
  end

  def primary_data
    data = { action: "onboarding#next" }
    data[:onboarding_target] = "count" if @count
    data
  end
end
