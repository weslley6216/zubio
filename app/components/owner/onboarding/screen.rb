class Components::Owner::Onboarding::Screen < Components::Base
  BACK_LABEL = "Voltar".freeze
  HEADER_CLASS = "flex items-center gap-3.5 px-6 pt-5 pb-3.5 lg:hidden".freeze
  BACK_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-full border border-line bg-surface".freeze
  BACK_ICON_CLASS = "h-5 w-5 text-ink".freeze
  GROUP_CLASS = "flex-grow text-[14px] leading-[normal] font-bold text-ink-muted".freeze
  COUNTER_CLASS = "text-[13px] leading-[normal] font-bold text-ink-subtle".freeze

  BAR_CLASS = "flex gap-1.5 px-6 lg:hidden".freeze
  SEGMENT_CLASS = "h-[5px] flex-grow rounded-full".freeze
  SEGMENT_FILLED_CLASS = "bg-(--theme-accent)".freeze
  SEGMENT_PLATFORM_CLASS = "bg-zubio".freeze
  SEGMENT_EMPTY_CLASS = "bg-line".freeze

  DESKTOP_PROGRESS_CLASS = "flex w-[420px] flex-col gap-2".freeze
  DESKTOP_POSITION_CLASS = "flex items-center justify-between text-[13px] leading-[normal] font-bold".freeze
  DESKTOP_GROUP_CLASS = "text-ink-muted".freeze
  DESKTOP_COUNTER_CLASS = "text-ink-subtle".freeze
  DESKTOP_SEGMENTS_CLASS = "flex gap-1.5".freeze

  BODY_CLASS = "flex flex-grow flex-col gap-3.5 overflow-y-auto lg:overflow-visible lg:px-0".freeze

  GUTTERS = {
    regular: { bar: "pb-6", body: "px-6", footer: "px-6 pt-3 pb-5" },
    journey: { bar: "pb-[22px]", body: "px-6", footer: "px-6 pt-4 pb-6" }
  }.freeze
  JOURNEY_PRIMARY_CLASS = "min-h-12.5 w-full rounded-xl bg-(--theme-accent) text-[16px] leading-[normal] font-extrabold text-(--theme-on-accent)".freeze
  PRIMARY_CLASS = "min-h-13 w-full rounded-xl bg-(--theme-accent) text-base font-extrabold text-(--theme-on-accent)".freeze
  PLATFORM_PRIMARY_CLASS = "min-h-12.5 w-full rounded-xl bg-zubio text-[16px] leading-[normal] font-extrabold text-on-zubio".freeze
  COLOR_CONFIRM_CLASS = "hidden customizing:block #{PLATFORM_PRIMARY_CLASS}".freeze
  SECONDARY_CLASS = "mt-2 min-h-11 w-full bg-none text-sm font-bold text-ink-muted".freeze
  LG_PRIMARY_CLASS = "lg:order-2 lg:mt-0 lg:w-auto lg:min-w-[220px] lg:px-4".freeze
  LG_SECONDARY_CLASS = "lg:order-1 lg:mt-0 lg:w-auto".freeze

  FOOTER_DESKTOP_CLASS = "lg:flex lg:items-center lg:gap-2.5 lg:border-t lg:border-line lg:bg-surface lg:px-10 lg:py-[17px]".freeze
  DESKTOP_BACK_CLASS = "hidden lg:inline-flex lg:min-h-12 lg:items-center lg:gap-2 lg:rounded-xl lg:border-[1.5px] lg:border-line-strong lg:px-4 lg:text-[15px] lg:leading-[normal] lg:font-extrabold lg:text-ink".freeze
  DESKTOP_BACK_ICON_CLASS = "h-[17px] w-[17px]".freeze
  SPACER_CLASS = "hidden lg:block lg:flex-grow".freeze

  def initialize(section:, group:, position:, primary:, total: 5, submit: false, secondary: nil, secondary_class: nil, count: false, hidden: false, platform_primary: false, platform_bar: false, gutter: :regular, preview: nil, color_confirm: nil)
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
    @preview = preview
    @color_confirm = color_confirm
  end

  def view_template(&block)
    section(class: "group/screen flex min-h-0 flex-grow flex-col", hidden: @hidden, data: section_data) do
      render_top_bar
      render_header
      render_bar
      render_body(&block)
      render_footer
    end
  end

  private

  def section_data
    { onboarding_target: "section", onboarding_section: @section, onboarding_ink: true }
  end

  def render_top_bar
    render Components::Owner::Onboarding::TopBar.new do
      div(class: DESKTOP_PROGRESS_CLASS, data: { desktop_progress: true }) do
        div(class: DESKTOP_POSITION_CLASS) do
          span(class: DESKTOP_GROUP_CLASS) { @group }
          span(class: DESKTOP_COUNTER_CLASS) { position_label }
        end
        div(class: DESKTOP_SEGMENTS_CLASS, data: { desktop_progress_bar: true }) { render_segments }
      end
    end
  end

  def render_header
    div(class: HEADER_CLASS) do
      button(type: "button", class: BACK_CLASS, aria_label: BACK_LABEL, data: { onboarding_target: "back", action: "onboarding#back" }) { render_back_icon }
      span(class: GROUP_CLASS) { @group }
      span(class: COUNTER_CLASS) { position_label }
    end
  end

  def render_back_icon
    render Components::Icon.new(:chevron_left, stroke_width: "2.2", class: BACK_ICON_CLASS)
  end

  def render_bar
    div(class: "#{BAR_CLASS} #{@gutter.fetch(:bar)}", data: { progress_bar: true }) { render_segments }
  end

  def render_segments
    @total.times { |index| div(class: "#{SEGMENT_CLASS} #{index < @position ? segment_filled_class : SEGMENT_EMPTY_CLASS}") }
  end

  def segment_filled_class
    @platform_bar ? SEGMENT_PLATFORM_CLASS : SEGMENT_FILLED_CLASS
  end

  def position_label = "#{@position} de #{@total}"

  def render_body(&block)
    div(class: "#{BODY_CLASS} #{@gutter.fetch(:body)}") do
      if @preview
        render Components::Owner::Onboarding::Split.new(preview: @preview), &block
      else
        yield
      end
    end
  end

  def render_footer
    div(class: "#{@gutter.fetch(:footer)} #{FOOTER_DESKTOP_CLASS}", data: { screen_footer: true }) do
      render_desktop_back
      div(class: SPACER_CLASS)
      render_primary
      render_color_confirm if @color_confirm
      render_secondary
    end
  end

  def render_desktop_back
    button(type: "button", class: DESKTOP_BACK_CLASS, data: { onboarding_target: "back", action: "onboarding#back" }) do
      render Components::Icon.new(:chevron_left, class: DESKTOP_BACK_ICON_CLASS)
      plain BACK_LABEL
    end
  end

  def render_primary
    if @submit
      button(type: "submit", class: "#{JOURNEY_PRIMARY_CLASS} #{LG_PRIMARY_CLASS}", data: { submit_lock_target: "button" }) { @primary }
    else
      button(type: "button", class: primary_class, data: primary_data) { @primary }
    end
  end

  def render_color_confirm
    button(type: "button", class: COLOR_CONFIRM_CLASS, data: { action: "onboarding#confirmColor" }) { @color_confirm }
  end

  def render_secondary
    return unless @secondary

    button(type: "button", class: [ SECONDARY_CLASS, @secondary_class, LG_SECONDARY_CLASS ], data: { action: "onboarding#next" }) { @secondary }
  end

  def primary_class
    [ primary_color_class, LG_PRIMARY_CLASS, ("customizing:hidden" if @color_confirm) ]
  end

  def primary_color_class
    return PLATFORM_PRIMARY_CLASS if @platform_primary

    @journey ? JOURNEY_PRIMARY_CLASS : PRIMARY_CLASS
  end

  def primary_data
    data = { action: "onboarding#next" }
    data[:onboarding_target] = "count" if @count
    data
  end
end
