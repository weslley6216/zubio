class Components::Owner::WorkingHours::Fields < Components::Base
  include Components::Form::Styles

  RANGE_LABEL = "Horário desses dias".freeze
  OPENS_LABEL = "Abre".freeze
  CLOSES_LABEL = "Fecha".freeze
  RANGE_JOINER = "até".freeze
  BREAK_TOGGLE_LABEL = "Paro para o almoço".freeze
  BREAK_STARTS_LABEL = "Início do intervalo".freeze
  BREAK_ENDS_LABEL = "Fim do intervalo".freeze
  BREAK_LEGEND = "Ninguém consegue marcar nesse intervalo.".freeze

  SHORTCUTS = [
    [ "Seg a Sex", [ 1, 2, 3, 4, 5 ] ],
    [ "Ter a Sáb", [ 2, 3, 4, 5, 6 ] ],
    [ "Todos", WorkingHour::WEEKDAYS ]
  ].freeze

  SHORTCUTS_ROW_CLASS = "flex items-center gap-2".freeze
  SHORTCUT_CLASS = "grid min-h-11 flex-1 place-items-center rounded-full border-[1.5px] border-line-strong text-[13px] leading-[normal] font-bold".freeze

  CHIPS_CLASS = "flex gap-[5px]".freeze
  CHIP_CLASS = "grid min-h-13 place-items-center rounded-[11px] border border-line-strong bg-surface text-[13px] leading-[normal] font-extrabold text-ink-muted peer-checked:border-2 peer-checked:border-(--theme-accent) peer-checked:bg-(--theme-accent-soft) peer-checked:text-(--theme-accent-ink)".freeze
  COUNTER_CLASS = "-mt-1 text-[12px] leading-[normal] font-semibold text-ink-muted".freeze

  ERROR_CLASS = "mt-1 text-sm text-danger".freeze

  RANGE_CARD_CLASS = "flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4".freeze
  RANGE_LABEL_CLASS = "#{SECTION_LABEL} leading-[normal] text-ink-subtle".freeze
  RANGE_ROW_CLASS = "flex items-center gap-2.5".freeze
  RANGE_JOINER_CLASS = "text-[14px] leading-[normal] text-ink journey:text-[15px]".freeze
  RANGE_ERROR_ID = "working_hours_range_error".freeze
  RANGE_FIELD_CLASS = "min-h-12 min-w-0 flex-1 justify-center rounded-[10px] border border-line-strong bg-surface text-center text-base font-bold journey:[&::-webkit-calendar-picker-indicator]:hidden journey:[&::-webkit-datetime-edit]:mx-auto journey:[&::-webkit-datetime-edit]:flex-none #{REFUSED}".freeze

  DIVIDER_CLASS = "h-px bg-line".freeze
  BREAK_TEXT_CLASS = "flex-1 text-[15px] leading-[normal] font-bold text-ink".freeze
  BREAK_FIELDS_CLASS = "flex flex-col gap-3".freeze
  BREAK_LEGEND_CLASS = "text-[12px] leading-[normal] text-ink-muted".freeze

  def initialize(schedule: nil)
    @schedule = schedule
  end

  def view_template
    render_weekdays
    render_schedule_card
  end

  private

  def render_weekdays
    render_shortcuts
    div(class: CHIPS_CLASS, data: { weekday_chips: true }) { WorkingHour::WEEKDAYS.each { |weekday| render_weekday_chip(weekday) } }
    span(class: COUNTER_CLASS, data: { onboarding_target: "dayCount" })
    render_error("weekdaysError", :weekdays, Onboarding::Schedule::NO_WEEKDAY_MESSAGE)
  end

  def render_weekday_chip(weekday)
    label(class: "flex-1") do
      input(type: "checkbox", name: "working_hours[weekdays][]", value: weekday, class: "peer sr-only",
        checked: marked?(weekday), data: { action: "change->onboarding#updateDayCount" })
      span(class: CHIP_CLASS) { WorkingHour::WEEKDAY_NAMES[weekday].first(3) }
    end
  end

  def render_shortcuts
    div(class: SHORTCUTS_ROW_CLASS) { SHORTCUTS.each { |label_text, weekdays| render_shortcut(label_text, weekdays) } }
  end

  def render_shortcut(label_text, weekdays)
    button(type: "button", class: SHORTCUT_CLASS,
      data: { action: "onboarding#applyShortcut", weekdays: weekdays.join(","), onboarding_target: "shortcut" }) { label_text }
  end

  def render_schedule_card
    div(class: RANGE_CARD_CLASS, data: { schedule_card: true, action: "input->onboarding#hideBreakErrors" }) do
      span(class: RANGE_LABEL_CLASS) { RANGE_LABEL }
      render_time_range([ :opens_at, OPENS_LABEL ], [ :closes_at, CLOSES_LABEL ], error_id: (RANGE_ERROR_ID if range_errors.any?), action: "input->onboarding#hideRangeError")
      render_range_error
      div(class: DIVIDER_CLASS)
      render_break
    end
  end

  def render_break
    div(class: RANGE_ROW_CLASS) do
      span(class: BREAK_TEXT_CLASS) { BREAK_TOGGLE_LABEL }
      render Components::Toggle.new(size: :large, data: { action: "change->onboarding#toggleBreak", onboarding_target: "breakToggle" })
    end
    div(class: BREAK_FIELDS_CLASS, data: { onboarding_target: "break" }, hidden: value_for(:break_starts_at).blank?) do
      render_time_range([ :break_starts_at, BREAK_STARTS_LABEL ], [ :break_ends_at, BREAK_ENDS_LABEL ], error_id: break_error_id)
      span(class: BREAK_LEGEND_CLASS) { BREAK_LEGEND }
    end
    render_error("breakInvertedError", :break_ends_at, Onboarding::Schedule::BREAK_INVERTED_MESSAGE)
    render_error("breakBoundsError", :break_ends_at, Onboarding::Schedule::BREAK_OUT_OF_BOUNDS_MESSAGE)
  end

  def render_range_error
    div(hidden: range_errors.empty?, data: { onboarding_target: "rangeError" }) do
      render Components::Form::Errors.new(messages: range_errors, id: RANGE_ERROR_ID, stacked: true)
    end
  end

  def range_errors = errors_for(:opens_at) + errors_for(:closes_at)

  def break_error_id
    return error_id("breakInvertedError") if errors_for(:break_ends_at).include?(Onboarding::Schedule::BREAK_INVERTED_MESSAGE)

    error_id("breakBoundsError") if errors_for(:break_ends_at).include?(Onboarding::Schedule::BREAK_OUT_OF_BOUNDS_MESSAGE)
  end

  def error_id(target) = "working_hours_#{target.underscore}"

  def render_time_range(starting, ending, error_id: nil, action: nil)
    div(class: RANGE_ROW_CLASS, data: { action: action }) do
      render_time_field(*starting, error_id)
      span(class: RANGE_JOINER_CLASS) { RANGE_JOINER }
      render_time_field(*ending, error_id)
    end
  end

  def render_error(target, attribute, message)
    p(id: error_id(target), class: ERROR_CLASS, hidden: errors_for(attribute).exclude?(message), role: "alert", data: { onboarding_target: target }) { message }
  end

  def render_time_field(name, label_text, error_id)
    input(type: "time", id: "working_hours_#{name}", aria_label: label_text, name: "working_hours[#{name}]",
      step: WorkingHour::MINUTE_STEP * 60, value: value_for(name),
      aria_invalid: ("true" if error_id), aria_describedby: error_id, class: RANGE_FIELD_CLASS)
  end

  def marked?(weekday) = @schedule ? @schedule.marked?(weekday) : false

  def value_for(name) = @schedule&.public_send(name)

  def errors_for(attribute) = @schedule ? @schedule.errors[attribute] : []
end
