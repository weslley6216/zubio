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

  CHIPS_CLASS = "grid grid-cols-4 gap-2".freeze
  CHIP_BASE_CLASS = "grid min-h-13 place-items-center rounded-xl text-sm".freeze
  CHIP_UNCHECKED_CLASS = "border border-line-strong bg-surface font-bold text-ink-muted peer-checked:border-2 peer-checked:border-brand-600 peer-checked:bg-brand-soft peer-checked:font-extrabold peer-checked:text-brand-ink".freeze
  COUNTER_CLASS = "mt-2 text-xs font-semibold text-ink-muted".freeze

  SHORTCUTS_ROW_CLASS = "mt-2 flex items-center gap-2".freeze
  SHORTCUT_CLASS = "min-h-11 flex-1 grid place-items-center rounded-full border-[1.5px] border-line-strong text-[13px] font-bold".freeze

  ANTICIPATED_ERROR_CLASS = "mt-1 text-sm text-danger".freeze

  RANGE_CARD_CLASS = "mt-4 grid gap-3 rounded-2xl border border-line bg-surface p-4".freeze
  RANGE_LABEL_CLASS = "#{SECTION_LABEL} text-ink-subtle".freeze
  RANGE_ROW_CLASS = "flex items-center gap-2.5".freeze
  RANGE_JOINER_CLASS = "text-sm text-ink".freeze
  RANGE_FIELD_CLASS = "flex-grow min-h-12 justify-center rounded-lg border border-line-strong text-center text-base font-bold".freeze

  BREAK_ROW_CLASS = "flex items-center justify-between gap-3 rounded-[10px] border border-line bg-surface-2 px-3.5 py-3".freeze
  BREAK_TEXT_CLASS = "block text-sm font-bold text-ink".freeze
  BREAK_CLASS = "grid gap-3".freeze
  BREAK_FIELDS_CLASS = "grid gap-2".freeze
  BREAK_LEGEND_CLASS = "text-xs text-ink-muted".freeze

  def initialize(schedule: nil)
    @schedule = schedule
  end

  def view_template
    render_weekdays
    render_schedule_card
  end

  private

  def render_weekdays
    div do
      div(class: CHIPS_CLASS) { WorkingHour::WEEKDAYS.each { |weekday| render_weekday_chip(weekday) } }
      render_shortcuts
      span(class: COUNTER_CLASS, data: { onboarding_target: "dayCount" })
      render Components::Form::Errors.new(messages: errors_for(:weekdays))
      render_anticipated_error("weekdaysError", Onboarding::Schedule::NO_WEEKDAY_MESSAGE)
    end
  end

  def render_weekday_chip(weekday)
    label(class: "block") do
      input(type: "checkbox", name: "working_hours[weekdays][]", value: weekday, class: "peer sr-only",
        checked: marked?(weekday), data: { action: "change->onboarding#updateDayCount" })
      span(class: "#{CHIP_BASE_CLASS} #{CHIP_UNCHECKED_CLASS}") { plain WorkingHour::WEEKDAY_NAMES[weekday].first(3) }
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
    div(class: RANGE_CARD_CLASS, data: { schedule_card: true }) do
      span(class: RANGE_LABEL_CLASS) { RANGE_LABEL }
      div(class: RANGE_ROW_CLASS) do
        render_time_field(:opens_at, OPENS_LABEL)
        span(class: RANGE_JOINER_CLASS) { RANGE_JOINER }
        render_time_field(:closes_at, CLOSES_LABEL)
      end
      render Components::Form::Errors.new(messages: errors_for(:opens_at) + errors_for(:closes_at))
      render_break
    end
  end

  def render_break
    div(class: BREAK_CLASS) do
      div(class: BREAK_ROW_CLASS) do
        span(class: BREAK_TEXT_CLASS) { BREAK_TOGGLE_LABEL }
        render Components::Toggle.new(data: { action: "change->onboarding#toggleBreak", onboarding_target: "breakToggle" })
      end
      div(class: BREAK_FIELDS_CLASS, data: { onboarding_target: "break" }, hidden: value_for(:break_starts_at).blank?) do
        div(class: RANGE_ROW_CLASS) do
          render_time_field(:break_starts_at, BREAK_STARTS_LABEL)
          span(class: RANGE_JOINER_CLASS) { RANGE_JOINER }
          render_time_field(:break_ends_at, BREAK_ENDS_LABEL)
        end
        p(class: BREAK_LEGEND_CLASS) { BREAK_LEGEND }
      end
      render Components::Form::Errors.new(messages: errors_for(:break_starts_at) + errors_for(:break_ends_at))
      render_anticipated_error("breakInvertedError", Onboarding::Schedule::BREAK_INVERTED_MESSAGE)
      render_anticipated_error("breakBoundsError", Onboarding::Schedule::BREAK_OUT_OF_BOUNDS_MESSAGE)
    end
  end

  def render_anticipated_error(target, message)
    p(class: ANTICIPATED_ERROR_CLASS, hidden: true, role: "alert", data: { onboarding_target: target }) { message }
  end

  def render_time_field(name, label_text)
    input(type: "time", id: "working_hours_#{name}", aria_label: label_text, name: "working_hours[#{name}]",
      step: WorkingHour::MINUTE_STEP * 60, value: value_for(name), class: RANGE_FIELD_CLASS)
  end

  def marked?(weekday) = @schedule ? @schedule.marked?(weekday) : false

  def value_for(name) = @schedule&.public_send(name)

  def errors_for(attribute) = @schedule ? @schedule.errors[attribute] : []
end
