class Views::Owner::Appointments::Index < Views::Base
  include Phlex::Rails::Helpers::TurboStreamFrom

  WEEKDAY_ABBR = Appointment::Labels::WEEKDAY_ABBR

  TODAY_LABEL = "HOJE".freeze

  LAYOUT_CLASS = "lg:grid lg:min-h-[calc(100dvh-67px)] lg:grid-cols-[minmax(0,1fr)_440px] lg:grid-rows-[auto_auto_auto_1fr]".freeze
  FLASH_CLASS = "#{Components::Owner::Panel::CONTENT_WIDE} grid gap-2 pt-4 lg:col-start-1 lg:row-start-1 lg:max-w-none lg:px-10".freeze
  STRIP_BAR_CLASS = "border-b border-line bg-surface lg:col-start-1 lg:row-start-3 lg:border-0 lg:bg-transparent lg:px-10 lg:pt-5".freeze
  STRIP_CLASS = "#{Components::Owner::Panel::CONTENT_WIDE} py-4 lg:max-w-none lg:p-0".freeze
  PILL_CLASS = "#{Components::DayPill::WEEK_ITEM} flex-col items-center justify-center gap-0.5 rounded-xl py-2.5 leading-[normal] lg:min-h-[58px] lg:py-0".freeze
  PILL_SELECTED_CLASS = "border border-brand-600 bg-brand-600 text-on-brand".freeze
  PILL_RESTING_CLASS = "border border-line bg-surface text-ink data-closed:border-dashed data-closed:border-line-strong data-closed:bg-transparent data-closed:text-ink-muted".freeze
  PILL_WEEKDAY_CLASS = "text-[10px] font-bold lg:text-[11px]".freeze
  PILL_NUMBER_CLASS = "text-[19px] font-extrabold tabular-nums lg:text-[20px]".freeze

  def initialize(tenant:, branding:, day:, days:, appointments:, current_section:, subtitle:, closed_days: [], out_of_hours: Set.new, selected: nil, selected_visit_number: nil, tenant_has_appointment: false)
    @tenant = tenant
    @branding = branding
    @day = day
    @days = days
    @closed_days = closed_days
    @appointments = appointments
    @out_of_hours = out_of_hours
    @current_section = current_section
    @subtitle = subtitle
    @selected = selected
    @selected_visit_number = selected_visit_number
    @tenant_has_appointment = tenant_has_appointment
  end

  def view_template
    render Views::Layouts::Application.new(title: "Agenda · #{@tenant.name}", branding: @branding, flash_in_content: true, page_refresh: :morph, panel: true) do
      div(data: { controller: "refresh-on-visible" }) { turbo_stream_from @tenant, :agenda }
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      div(class: LAYOUT_CLASS, data: { controller: "frame-cache", frame_cache_frame_value: Components::Owner::AgendaDay::FRAME_ID }) do
        render_day_selector_bar
        render Components::FlashBanner.new(container_class: FLASH_CLASS)
        render Components::Owner::AgendaDay.new(tenant: @tenant, branding: @branding, day: @day, appointments: @appointments,
          out_of_hours: @out_of_hours, selected: @selected, selected_visit_number: @selected_visit_number, tenant_has_appointment: @tenant_has_appointment)
      end
    end
  end

  private

  def render_day_selector_bar
    div(class: STRIP_BAR_CLASS) do
      div(class: STRIP_CLASS) do
        render Components::DayStripOverflow.new(grid_from: :lg) do |strip|
          div(class: "#{Components::DayPill::SCROLLER} #{strip.gutter}", data: {
            day_selector: true, controller: "day-selector",
            day_selector_selected_class: PILL_SELECTED_CLASS,
            day_selector_resting_class: PILL_RESTING_CLASS,
            frame_cache_target: "strip",
            **Components::DayStripOverflow::SCROLLER_DATA
          }) { @days.each { |date| render_day_pill(date) } }
        end
      end
    end
  end

  def render_day_pill(date)
    selected = date == @day
    a(href: owner_appointments_path(day: date.iso8601),
      class: [ PILL_CLASS, (selected ? PILL_SELECTED_CLASS : PILL_RESTING_CLASS) ],
      data: { day: date.iso8601, closed: @closed_days.include?(date), day_selector_target: (selected ? "selected" : nil),
              day_title: Components::LongDate.new(date: date).call, turbo_prefetch: "false",
              turbo_frame: Components::Owner::AgendaDay::FRAME_ID, turbo_action: "advance", action: "day-selector#mark" },
      aria_current: selected ? "date" : nil) do
      span(class: PILL_WEEKDAY_CLASS) { day_label(date) }
      span(class: PILL_NUMBER_CLASS) { date.strftime("%d") }
    end
  end

  def day_label(date) = date == Date.current ? TODAY_LABEL : WEEKDAY_ABBR[date.wday]
end
