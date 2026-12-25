class Components::Owner::TodayCard < Components::Base
  EMPTY_TITLE = "Nenhum agendamento hoje.".freeze
  AGENDA_LINK_LABEL = "Ver agenda completa".freeze

  CARD_CLASS = "grid gap-4 rounded-2xl border border-line bg-surface p-6 shadow-[0_1px_2px_rgba(14,26,36,0.04)]".freeze
  HEADER_CLASS = "flex items-baseline gap-2.5".freeze
  TITLE_CLASS = "flex-grow text-[18px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  COUNT_CLASS = "text-[13px] leading-[normal] font-bold text-ink-muted".freeze
  ROWS_CLASS = "grid gap-2".freeze
  ROW_CLASS = "flex items-center gap-4 rounded-xl border px-[18px] py-3.5".freeze
  TIME_COLUMN_CLASS = "flex w-14 flex-none flex-col".freeze
  TIME_CLASS = "text-base leading-[normal] font-extrabold tabular-nums".freeze
  DURATION_CLASS = "text-[11px] leading-[normal] tabular-nums text-ink-muted".freeze
  DIVIDER_CLASS = "w-px self-stretch".freeze
  TEXT_COLUMN_CLASS = "flex min-w-0 flex-grow flex-col gap-0.5".freeze
  CLIENT_CLASS = "text-sm leading-[normal] font-bold text-ink".freeze
  SERVICE_CLASS = "text-[12px] leading-[normal] text-ink-muted".freeze
  BADGE_CLASS = "shrink-0 rounded-full px-2.5 py-1 text-[11px] leading-[normal] font-extrabold whitespace-nowrap".freeze
  CONFIRMED_BADGE_CLASS = "bg-(--theme-accent-soft) text-(--theme-accent-soft-ink)".freeze
  AGENDA_LINK_CLASS = "flex items-center justify-self-start gap-1.5 text-sm leading-[normal] font-bold text-(--theme-accent-ink)".freeze
  AGENDA_LINK_ICON_CLASS = "h-4 w-4 flex-none".freeze

  WEEKDAY_NAMES = Appointment::Labels::WEEKDAY_NAMES
  MONTH_ABBR = Appointment::Labels::MONTH_ABBR

  def initialize(day:, appointments:, out_of_hours:, agenda_path:)
    @day = day
    @appointments = appointments
    @out_of_hours = out_of_hours
    @agenda_path = agenda_path
  end

  def view_template
    div(class: CARD_CLASS, data: { today_card: true }) do
      render_header
      occupying.any? ? render_rows : render_empty_state
      render_agenda_link
    end
  end

  private

  def occupying = @occupying ||= @appointments.reject(&:cancelled?)

  def render_header
    div(class: HEADER_CLASS) do
      span(class: TITLE_CLASS) { "Hoje, #{day_label}" }
      span(class: COUNT_CLASS) { count_label }
    end
  end

  def day_label = "#{WEEKDAY_NAMES[@day.wday].downcase} #{@day.day} #{MONTH_ABBR[@day.month - 1]}"

  def count_label
    count = occupying.count
    "#{count} #{count == 1 ? 'atendimento' : 'atendimentos'}"
  end

  def render_rows
    div(class: ROWS_CLASS) { occupying.each { |appointment| render_row(appointment) } }
  end

  def render_row(appointment)
    out_of_hours = @out_of_hours.include?(appointment)

    div(class: "#{ROW_CLASS} #{out_of_hours ? 'border-danger' : 'border-line'}", data: { today_row: true }) do
      div(class: TIME_COLUMN_CLASS) do
        span(class: "#{TIME_CLASS} #{out_of_hours ? 'text-danger' : 'text-ink'}") { appointment.starts_at.strftime("%H:%M") }
        span(class: DURATION_CLASS) { ::Service::Duration.minutes_label(appointment.service.duration_minutes) }
      end
      div(class: "#{DIVIDER_CLASS} #{out_of_hours ? 'bg-danger' : 'bg-line'}")
      div(class: TEXT_COLUMN_CLASS) do
        span(class: CLIENT_CLASS) { appointment.client.name }
        span(class: SERVICE_CLASS) { appointment.service.name }
      end
      render_badge(appointment, out_of_hours)
    end
  end

  def render_badge(appointment, out_of_hours)
    badge = out_of_hours ? { label: Components::Owner::AppointmentRow::OUT_OF_HOURS_LABEL, tone: :danger } : Components::Owner::AppointmentRow::STATUS_BADGES.fetch(appointment.status)
    tone_class = badge.fetch(:tone) == :neutral ? CONFIRMED_BADGE_CLASS : Components::Badge::TONES.fetch(badge.fetch(:tone))

    span(class: "#{BADGE_CLASS} #{tone_class}") { badge.fetch(:label) }
  end

  def render_empty_state
    p(class: "text-sm leading-[normal] text-ink-muted") { EMPTY_TITLE }
  end

  def render_agenda_link
    a(href: @agenda_path, class: AGENDA_LINK_CLASS) do
      plain AGENDA_LINK_LABEL
      render Components::Icon.new(:chevron_right, stroke_width: "2.5", class: AGENDA_LINK_ICON_CLASS)
    end
  end
end
