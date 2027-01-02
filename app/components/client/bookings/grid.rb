class Components::Client::Bookings::Grid < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag

  FRAME_ID = "booking-grid".freeze
  TAKEN_LABEL = "ocupado".freeze
  NO_SERVICE_MESSAGE = "Não há atendimento nesse dia.".freeze
  FULLY_BOOKED_MESSAGE = "Não há mais horários livres nesse dia.".freeze
  REASON_MESSAGES = { no_working_day: NO_SERVICE_MESSAGE, day_off: NO_SERVICE_MESSAGE, fully_booked: FULLY_BOOKED_MESSAGE }.freeze

  WRAPPER_CLASS = "relative rounded-2xl bg-(--theme-card) p-3 text-(--theme-on-card)".freeze
  GRID_CLASS = "grid grid-cols-3 gap-2".freeze
  SLOTS_CLASS = "lg:grid lg:grid-cols-3 lg:gap-2".freeze
  PERIOD_CLASS = "#{GRID_CLASS} lg:contents".freeze
  SLOT_BASE_CLASS = "grid min-h-[46px] place-items-center rounded-[10px] text-[15px] font-extrabold tabular-nums".freeze
  SLOT_FREE_CLASS = "bg-(--theme-card-chip) text-(--theme-on-card) aria-pressed:bg-(--theme-accent) aria-pressed:text-(--theme-on-accent) aria-pressed:ring-2 aria-pressed:ring-inset aria-pressed:ring-[color:var(--theme-selected-ring,transparent)]".freeze
  SLOT_TAKEN_CLASS = "box-content border-[1.5px] border-dashed border-(--theme-on-card-muted) bg-(--theme-card) text-(--theme-on-card-muted) line-through".freeze
  REASON_CLASS = "p-3 text-[14px] text-(--theme-on-card-muted)".freeze
  SKELETON_CLASS = "#{GRID_CLASS} absolute inset-3 grid-rows-[repeat(auto-fill,46px)] auto-rows-[0px] overflow-hidden".freeze
  SKELETON_SLOT_CLASS = "rounded-[10px] bg-line-strong motion-safe:animate-pulse".freeze
  SKELETON_PIECES = 8

  TABS_CLASS = "flex gap-1.5 rounded-xl bg-(--theme-bg-tint) p-1 lg:hidden".freeze
  TAB_BASE_CLASS = "min-h-11 flex-1 rounded-[9px] text-[14px] font-extrabold".freeze
  TAB_ACTIVE_CLASS = "bg-(--theme-card) text-(--theme-on-card)".freeze
  TAB_RESTING_CLASS = "bg-transparent text-(--theme-on-bg)".freeze

  def initialize(slots:, taken_slots:, reason:, selected_slot:, reason_messages: REASON_MESSAGES)
    @slots = slots
    @taken_slots = taken_slots
    @reason = reason
    @selected_slot = selected_slot
    @reason_messages = reason_messages
  end

  def view_template
    turbo_frame_tag(FRAME_ID, class: "contents", data: frame_data) do
      render_tabs if show_tabs?
      div(class: WRAPPER_CLASS) do
        div(data: { frame_content: true }) { @reason == :bookable ? render_grid : render_reason }
        render_skeleton
      end
    end
  end

  private

  def day_periods
    @day_periods ||= Appointment::DayPeriods.new(slots: @slots, taken_slots: @taken_slots)
  end

  def show_tabs? = @reason == :bookable && day_periods.multiple?

  def frame_data
    base = { action: "frame-cache:revalidated->slot-selector#reconcile" }
    return base unless @reason == :bookable

    base.merge(controller: "period-tabs", period_tabs_open_value: day_periods.open_key(@selected_slot).to_s,
      period_tabs_active_class: TAB_ACTIVE_CLASS, period_tabs_resting_class: TAB_RESTING_CLASS)
  end

  def render_tabs
    open_key = day_periods.open_key(@selected_slot)
    nav(class: TABS_CLASS, data: { period_tabs: true }) do
      day_periods.periods.each { |period| render_tab(period, active: period.key == open_key) }
    end
  end

  def render_tab(period, active:)
    button(type: "button", aria_pressed: active.to_s, class: [ TAB_BASE_CLASS, active ? TAB_ACTIVE_CLASS : TAB_RESTING_CLASS ],
      data: { period_tab: true, period_key: period.key, period_tabs_target: "tab", action: "period-tabs#select" }) { "#{period.label} · #{period.count}" }
  end

  def render_skeleton
    div(aria_hidden: "true", data: { skeleton: true }, class: SKELETON_CLASS) do
      SKELETON_PIECES.times { div(class: SKELETON_SLOT_CLASS) }
    end
  end

  def render_grid
    open_key = day_periods.open_key(@selected_slot)
    div(class: SLOTS_CLASS, data: { slots: true }) do
      day_periods.periods.each { |period| render_period(period, hidden: period.key != open_key) }
    end
  end

  def render_period(period, hidden:)
    section(class: PERIOD_CLASS, hidden: hidden, data: { period: true, period_key: period.key, period_tabs_target: "period" }) do
      (period.free + period.taken).sort.each { |slot| period.taken.include?(slot) ? render_taken_slot(slot) : render_free_slot(slot) }
    end
  end

  def render_free_slot(slot)
    button(type: "button", aria_pressed: (slot == @selected_slot).to_s,
      data: { slot: true, starts_at: slot.iso8601, time: slot.strftime("%H:%M"), slot_selector_target: "slot", action: "slot-selector#select" },
      class: [ SLOT_BASE_CLASS, SLOT_FREE_CLASS ]) { slot.strftime("%H:%M") }
  end

  def render_taken_slot(slot)
    time = slot.strftime("%H:%M")
    span(class: [ SLOT_BASE_CLASS, SLOT_TAKEN_CLASS ], data: { slot_taken: true }, aria_label: "#{time}, #{TAKEN_LABEL}") { time }
  end

  def render_reason
    p(class: REASON_CLASS) { @reason_messages.fetch(@reason) }
  end
end
