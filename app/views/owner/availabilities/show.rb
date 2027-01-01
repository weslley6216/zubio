class Views::Owner::Availabilities::Show < Views::Base
  WEEKDAY_ABBR = Appointment::Labels::WEEKDAY_ABBR
  TODAY_LABEL = Views::Owner::Appointments::New::DAY_PILL_TODAY_LABEL

  PAGE_CLASS = Views::Owner::ScheduleExceptions::Index::PAGE_CLASS
  HEADING_ROW_CLASS = Views::Owner::ScheduleExceptions::Index::HEADING_ROW_CLASS
  HEADING_TEXT_CLASS = Views::Owner::ScheduleExceptions::Index::HEADING_TEXT_CLASS
  HEADING_CLASS = Views::Owner::ScheduleExceptions::Index::HEADING_CLASS
  SUBTITLE_CLASS = Views::Owner::ScheduleExceptions::Index::SUBTITLE_CLASS
  PREVIEW_CLASS = "flex min-w-0 flex-col gap-[18px] leading-[normal]".freeze
  SECTION_CLASS = Views::Owner::Appointments::New::SECTION_CLASS
  SECTION_LABEL_CLASS = Views::Owner::Appointments::New::SECTION_LABEL_CLASS
  SERVICE_SELECT_WRAPPER_CLASS = Views::Owner::Appointments::New::SERVICE_SELECT_WRAPPER_CLASS
  SERVICE_SELECT_CLASS = Views::Owner::Appointments::New::SERVICE_SELECT_CLASS
  SERVICE_CHEVRON_CLASS = Views::Owner::Appointments::New::SERVICE_CHEVRON_CLASS
  SELECTOR_CLASS = Components::DayPill::STRIP
  DAY_BASE_CLASS = "#{Components::DayPill::ITEM} #{Components::DayPill::FRAME}".freeze
  DAY_SELECTED_CLASS = Components::DayPill::SELECTED
  DAY_RESTING_CLASS = Components::DayPill::RESTING
  DAY_DISABLED_CLASS = Components::DayPill::DISABLED
  DAY_WEEKDAY_CLASS = Components::DayPill::WEEKDAY
  DAY_WEEKDAY_RESTING_CLASS = Components::DayPill::WEEKDAY_RESTING
  DAY_NUMBER_CLASS = Components::DayPill::NUMBER

  EMPTY_CLASS = Views::Owner::Services::Index::EMPTY_CLASS
  EMPTY_TITLE_CLASS = Views::Owner::Services::Index::EMPTY_TITLE_CLASS
  EMPTY_BODY_CLASS = Views::Owner::Services::Index::EMPTY_BODY_CLASS
  ACTION_CLASS = Views::Owner::Services::Index::ACTION_CLASS

  def initialize(tenant:, branding:, services:, service:, published:, current_section:, subtitle:,
    reason_messages: {}, days: [], reasons: {}, selected_day: nil, slots: [], taken_slots: [], reason: nil)
    @tenant = tenant
    @branding = branding
    @services = services
    @service = service
    @published = published
    @current_section = current_section
    @subtitle = subtitle
    @reason_messages = reason_messages
    @days = days
    @reasons = reasons
    @selected_day = selected_day
    @slots = slots
    @taken_slots = taken_slots
    @reason = reason
  end

  def view_template
    render Views::Layouts::Application.new(title: "#{I18n.t("owner.availabilities.title")} · #{@tenant.name}", branding: @branding, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::Owner::ScheduleTabs.new(current: :preview, variant: :bar)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: PAGE_CLASS) do
        render_heading
        render_body
      end
    end
  end

  private

  def render_heading
    div(class: HEADING_ROW_CLASS) do
      div(class: HEADING_TEXT_CLASS) do
        h1(class: HEADING_CLASS) { I18n.t("owner.availabilities.title") }
        p(class: SUBTITLE_CLASS) { I18n.t("owner.availabilities.subtitle") }
      end
      render Components::Owner::ScheduleTabs.new(current: :preview)
    end
  end

  def render_body
    return render_no_service if @service.nil?

    @published ? render_preview : render_unpublished
  end

  def render_preview
    div(class: PREVIEW_CLASS, data: { controller: "service-selector", service_selector_url_value: owner_availability_path }) do
      render_service_section
      render_day_section
      render_time_section
    end
  end

  def render_time_section
    div(class: SECTION_CLASS) do
      span(class: SECTION_LABEL_CLASS) { Views::Owner::Appointments::New::TIME_LABEL }
      render Components::Client::Bookings::Grid.new(slots: @slots, taken_slots: @taken_slots, reason: @reason, selected_slot: nil, reason_messages: @reason_messages)
    end
  end

  def render_service_section
    div(class: SECTION_CLASS) do
      span(class: SECTION_LABEL_CLASS) { I18n.t("owner.availabilities.service_label") }
      div(class: SERVICE_SELECT_WRAPPER_CLASS) do
        select(name: "service_id", class: SERVICE_SELECT_CLASS, data: { service_selector_target: "select", action: "change->service-selector#reload" }) do
          @services.each { |service| option(value: service.id, selected: service == @service) { service_option_label(service) } }
        end
        render_chevron_icon
      end
    end
  end

  def service_option_label(service)
    "#{service.name} · #{::Service::Duration.minutes_label(service.duration_minutes)}"
  end

  def render_chevron_icon
    render Components::Icon.new(:chevron_down, class: SERVICE_CHEVRON_CLASS)
  end

  def render_day_section
    div(class: SECTION_CLASS) do
      span(class: SECTION_LABEL_CLASS) { I18n.t("owner.availabilities.day_label") }
      div(class: SELECTOR_CLASS, data: { day_selector: true, controller: "day-selector",
        day_selector_selected_class: DAY_SELECTED_CLASS, day_selector_resting_class: DAY_RESTING_CLASS,
        day_selector_closed_class: DAY_DISABLED_CLASS, day_selector_weekday_resting_class: DAY_WEEKDAY_RESTING_CLASS }) { @days.each { |date| render_day(date) } }
    end
  end

  def render_day(date)
    selected = date == @selected_day
    bookable = @reasons[date] == :bookable
    a(href: owner_availability_path(service_id: @service.id, day: date.iso8601),
      class: [ DAY_BASE_CLASS, selected ? DAY_SELECTED_CLASS : (bookable ? DAY_RESTING_CLASS : DAY_DISABLED_CLASS) ],
      data: { day: date.iso8601, closed_day: !bookable, day_selector_target: (selected ? "selected" : nil),
              turbo_frame: Components::Client::Bookings::Grid::FRAME_ID, turbo_action: "advance", action: "day-selector#mark" },
      aria_current: (selected ? "date" : nil)) do
      span(class: [ DAY_WEEKDAY_CLASS, (DAY_WEEKDAY_RESTING_CLASS if bookable && !selected) ]) { day_pill_label(date) }
      span(class: DAY_NUMBER_CLASS) { date.strftime("%d") }
    end
  end

  def day_pill_label(date) = date == Date.current ? TODAY_LABEL : WEEKDAY_ABBR[date.wday]

  def render_no_service
    div(class: EMPTY_CLASS) do
      h2(class: EMPTY_TITLE_CLASS) { Views::Owner::Services::Index::EMPTY_TITLE }
      p(class: EMPTY_BODY_CLASS) { Views::Owner::Services::Index::EMPTY_BODY }
      a(href: new_owner_service_path, class: ACTION_CLASS) { Views::Owner::Services::Index::FIRST_LABEL }
    end
  end

  def render_unpublished
    div(class: EMPTY_CLASS) do
      h2(class: EMPTY_TITLE_CLASS) { I18n.t("owner.availabilities.unpublished_title") }
      p(class: EMPTY_BODY_CLASS) { I18n.t("owner.availabilities.unpublished_body") }
      a(href: edit_owner_working_hours_path, class: ACTION_CLASS) { I18n.t("owner.availabilities.unpublished_cta") }
    end
  end
end
