class Components::Client::Bookings::Panel < Components::Base
  include Phlex::Rails::Helpers::FormWith

  DAY_STEP = "Dia".freeze
  TIME_STEP = "Horário".freeze
  DAYS_OFF_HINT = "Dias em cinza: sem horário livre.".freeze
  DAY_OFF_HINT = "%<weekday>s está em cinza: sem horário livre.".freeze
  UNPUBLISHED_MESSAGE = "Este estabelecimento ainda não publicou horários.".freeze
  CONFIRM_LABEL = "Confirmar".freeze
  CONTINUE_LABEL = "Continuar".freeze
  SUMMARY_SEPARATOR = " · ".freeze
  EMBEDDED_TITLE = "Agendar".freeze
  SCHEDULE_TITLE = "Escolha o horário".freeze
  DATA_STEP = "Seus dados".freeze
  NAME_LABEL = "Nome".freeze
  NAME_PLACEHOLDER = "Como você se chama".freeze
  PHONE_LABEL = "WhatsApp".freeze
  PHONE_PLACEHOLDER = "(11) 90000-0000".freeze
  CHOOSE_TIME_PROMPT = "Escolha um horário".freeze
  DATA_DIVIDER = "ou sem conta".freeze
  SLOT_TAKEN_NOTICE = "Esse horário acabou de ser ocupado. Escolha outro.".freeze
  SLOT_TAKEN_NOTICE_CLASS = "text-[12px] font-bold text-(--theme-danger-on-bg)".freeze

  EMBEDDED_TITLE_CLASS = "text-[13px] font-extrabold tracking-[0.08em] text-(--theme-on-bg-muted) uppercase".freeze
  TITLE_CLASS = "text-[24px] leading-[1.2] font-extrabold tracking-[-0.02em]".freeze
  DATA_HEADER_CLASS = "flex flex-col gap-1 mb-0.5".freeze
  DATA_SUBTITLE_CLASS = "text-[14px] leading-[1.45] text-(--theme-on-bg-muted)".freeze

  FORM_CLASS = "contents".freeze
  EMBEDDED_FORM_CLASS = "flex h-full flex-col gap-3".freeze
  SCREEN_CLASS = "flex min-w-0 flex-grow flex-col".freeze
  MAIN_CLASS = "flex min-w-0 flex-grow flex-col gap-3 px-5 pt-2 pb-[120px]".freeze
  EMBEDDED_MAIN_CLASS = "flex min-w-0 flex-col gap-3 leading-[normal] [&_[data-slot]]:min-h-11 [&_[data-slot-taken]]:min-h-11".freeze
  STEP_CLASS = "flex min-w-0 flex-col gap-3".freeze
  STEP_LABEL_ROW_CLASS = "flex items-center gap-2.5".freeze
  STEP_NUMBER_CLASS = "grid h-6 w-6 place-items-center rounded-full bg-(--theme-bg-tint) text-[12px] font-extrabold".freeze
  STEP_TITLE_CLASS = "text-[15px] font-extrabold".freeze
  SERVICE_ROW_CLASS = "flex items-center gap-3 rounded-2xl bg-(--theme-card) p-4 text-(--theme-on-card)".freeze
  SERVICE_TEXT_CLASS = "flex min-w-0 flex-grow flex-col gap-0.5".freeze
  SERVICE_NAME_CLASS = "text-[15px] font-extrabold".freeze
  SERVICE_META_CLASS = "text-[12px] whitespace-nowrap tabular-nums text-(--theme-on-card-muted)".freeze
  SERVICE_PRICE_CLASS = "flex-none rounded-full bg-(--theme-bg) px-3 py-[7px] text-[13px] font-extrabold whitespace-nowrap text-(--theme-on-bg)".freeze
  DAY_PANEL_CLASS = "rounded-2xl bg-(--theme-card) py-3 text-(--theme-on-card)".freeze
  SELECTOR_CLASS = "flex snap-x snap-mandatory gap-1.5 overflow-x-auto overscroll-x-contain [scrollbar-width:none] [&::-webkit-scrollbar]:hidden sm:grid sm:grid-cols-7 sm:overflow-visible".freeze
  DAY_BASE_CLASS = "flex min-h-[58px] shrink-0 basis-[calc((100%-1.5rem)/5)] snap-start flex-col items-center justify-center rounded-xl leading-[normal]".freeze
  DAY_SELECTED_CLASS = "bg-(--theme-accent) text-(--theme-on-accent) ring-2 ring-inset ring-[color:var(--theme-selected-ring,transparent)]".freeze
  DAY_FREE_CLASS = "bg-(--theme-card-chip) text-(--theme-on-card)".freeze
  DAY_DISABLED_CLASS = "border-[1.5px] border-dashed border-(--theme-on-card-muted) bg-(--theme-card) text-(--theme-on-card-muted)".freeze
  DAY_WEEKDAY_CLASS = "text-[12px] font-bold".freeze
  DAY_WEEKDAY_FREE_CLASS = "text-(--theme-on-card)".freeze
  DAY_NUMBER_CLASS = "text-[17px] font-extrabold".freeze
  EMBEDDED_DAY_NUMBER_CLASS = "text-[18px] font-extrabold".freeze
  HINT_CLASS = "text-[12px] text-(--theme-on-bg-muted)".freeze
  UNPUBLISHED_CLASS = "rounded-xl bg-(--theme-card) p-6 text-[14px] text-(--theme-on-card-muted)".freeze
  CONFIRM_BAR_CLASS = "group/confirm sticky bottom-0 -mt-[100px] flex items-center gap-3 border-t border-(--theme-ghost) bg-(--theme-bg) px-5 pt-3.5 pb-[calc(22px+env(safe-area-inset-bottom,0px))] text-(--theme-on-bg)".freeze
  EMBEDDED_CONFIRM_BAR_CLASS = "group/confirm mt-auto flex".freeze
  CONFIRM_NAME_CLASS = "text-[14px] font-extrabold".freeze
  CONFIRM_META_CLASS = "text-[12px] tabular-nums text-(--theme-on-bg-muted)".freeze
  CONFIRM_PROMPT_CLASS = CONFIRM_META_CLASS
  CONFIRM_SUMMARY_CLASS = "flex min-w-0 flex-grow flex-col gap-0.5".freeze
  EMBEDDED_CONFIRM_SUMMARY_CLASS = "hidden".freeze
  CONFIRM_BUTTON_BASE_CLASS = "bg-(--theme-accent) px-4 font-extrabold text-(--theme-on-accent) disabled:bg-(--theme-card-chip) disabled:text-(--theme-on-card-muted) group-has-[[data-summary-prompt]:not([hidden])]/confirm:border group-has-[[data-summary-prompt]:not([hidden])]/confirm:border-dashed group-has-[[data-summary-prompt]:not([hidden])]/confirm:border-(--theme-ghost) group-has-[[data-summary-prompt]:not([hidden])]/confirm:bg-(--theme-bg-tint) group-has-[[data-summary-prompt]:not([hidden])]/confirm:text-(--theme-on-bg-muted)".freeze
  CONFIRM_BUTTON_CLASS = "min-h-[50px] flex-none rounded-xl text-[15px]".freeze
  EMBEDDED_CONFIRM_BUTTON_CLASS = "min-h-[50px] w-full rounded-xl text-[16px]".freeze
  DATA_CARD_CLASS = "rounded-2xl bg-(--theme-card) p-3 text-(--theme-on-card)".freeze
  DATA_COLUMN_CLASS = "flex flex-col gap-3 p-1".freeze
  DATA_DIVIDER_CLASS = "flex items-center gap-2.5 text-[12px] text-(--theme-on-card-muted)".freeze
  DATA_DIVIDER_LINE_CLASS = "h-px flex-1 bg-(--theme-card-line)".freeze
  FIELDS_CLASS = "contents".freeze
  EMBEDDED_FIELDS_CLASS = "grid grid-cols-2 gap-2.5".freeze
  FIELD_WRAPPER_CLASS = "flex min-w-0 flex-col gap-1.5".freeze
  FIELD_LABEL_CLASS = "text-[12px] font-bold text-(--theme-on-card-muted)".freeze
  FIELD_CLASS = "min-h-[48px] w-full rounded-[10px] border border-(--theme-field-line) bg-white px-3.5 text-base font-medium text-(--theme-on-card) placeholder:text-(--theme-on-card-muted) focus:outline-none focus:ring-2 focus:ring-(--theme-focus) aria-invalid:border-2 aria-invalid:border-(--theme-danger-on-card) aria-invalid:focus:ring-[3px] aria-invalid:focus:ring-(--theme-danger-on-card)/20".freeze

  def initialize(service:, published:, days: [], reasons: {}, selected_day: nil, slots: [], taken_slots: [], reason: nil,
    selected_slot: nil, slot_taken: false, client_name: nil, client_phone: nil, name_errors: [], phone_errors: [], signed_in: false, embedded: false)
    @service = service
    @published = published
    @days = days
    @reasons = reasons
    @selected_day = selected_day
    @slots = slots
    @taken_slots = taken_slots
    @reason = reason
    @selected_slot = selected_slot
    @slot_taken = slot_taken
    @client_name = client_name
    @client_phone = client_phone
    @name_errors = name_errors
    @phone_errors = phone_errors
    @signed_in = signed_in
    @embedded = embedded
  end

  def view_template
    @published ? render_published : render_unpublished_main
  end

  private

  def render_service_card
    div(class: SERVICE_ROW_CLASS) do
      div(class: SERVICE_TEXT_CLASS) do
        span(class: SERVICE_NAME_CLASS) { @service.name }
        span(class: SERVICE_META_CLASS) { ::Service::Duration.compact_label(@service.duration_minutes) }
      end
      span(class: SERVICE_PRICE_CLASS, data: { price: true }) { price_label }
    end
  end

  def render_step(number, title, hidden: false, step_data: {}, &)
    div(class: STEP_CLASS, hidden: hidden, data: step_data) do
      div(class: STEP_LABEL_ROW_CLASS) do
        span(class: STEP_NUMBER_CLASS) { number.to_s }
        span(class: STEP_TITLE_CLASS) { title }
      end
      yield
    end
  end

  def render_published
    form_with(url: client_service_booking_path(@service), method: :post, class: embedded_class(FORM_CLASS, EMBEDDED_FORM_CLASS), data: {
      turbo: false, controller: "slot-selector submit-lock field-errors", submit_lock_label_value: "Confirmando…",
      action: Views::Base::SUBMIT_LOCK_ACTIONS, **day_label_data, **mobile_slot_selector_data
    }) do
      @embedded ? render_embedded_screens : render_mobile_screens
      input(type: "hidden", name: "starts_at", value: @selected_slot&.iso8601, data: { slot_selector_target: "input" })
      render_embedded_confirmation_bar if @embedded
    end
  end

  def render_embedded_screens
    div(class: EMBEDDED_MAIN_CLASS) do
      render_embedded_title
      render_schedule_steps
    end
  end

  def render_embedded_title
    h2(class: EMBEDDED_TITLE_CLASS, data: { panel_title: true }) { "#{EMBEDDED_TITLE}#{SUMMARY_SEPARATOR}#{@service.name}" }
  end

  def render_mobile_screens
    render_schedule_screen
    render_mobile_data_screen unless @signed_in
  end

  def render_unpublished_main
    if @embedded
      div(class: EMBEDDED_MAIN_CLASS) { render_embedded_title; render_unpublished }
    else
      main(class: MAIN_CLASS) { render_service_card; render_unpublished }
    end
  end

  def embedded_class(standalone, embedded) = @embedded ? embedded : standalone

  def start_step
    !@signed_in && (@name_errors.any? || @phone_errors.any?) ? :data : :schedule
  end

  def day_label_data
    return {} unless @embedded

    { slot_selector_include_day_value: true, slot_selector_day_value: day_label, slot_selector_time_prefix_value: "· ",
      slot_selector_empty_label_value: CHOOSE_TIME_PROMPT }
  end

  def mobile_slot_selector_data
    return {} if @embedded || @signed_in

    { slot_selector_append_time_value: false, slot_selector_label_value: CONTINUE_LABEL }
  end

  def render_schedule_steps
    div(class: "contents", data: { controller: "frame-cache", frame_cache_frame_value: Components::Client::Bookings::Grid::FRAME_ID }) do
      render_step(1, DAY_STEP) do
        render_day_selector
        render_days_off_hint
      end
      render_step(2, TIME_STEP) do
        render Components::Client::Bookings::Grid.new(
          slots: @slots, taken_slots: @taken_slots, reason: @reason, selected_slot: @selected_slot
        )
        render_slot_taken_notice
      end
    end
    render_data_step unless @signed_in
  end

  def render_schedule_screen
    main(class: SCREEN_CLASS, hidden: start_step != :schedule, data: { booking_step: "schedule", booking_steps_target: "schedule" }) do
      div(class: MAIN_CLASS) do
        h1(class: TITLE_CLASS) { SCHEDULE_TITLE }
        render_service_card
        div(class: "contents", data: { controller: "frame-cache", frame_cache_frame_value: Components::Client::Bookings::Grid::FRAME_ID }) do
          render_day_selector
          render_days_off_hint
          render Components::Client::Bookings::Grid.new(slots: @slots, taken_slots: @taken_slots, reason: @reason, selected_slot: @selected_slot)
        end
        render_slot_taken_notice
      end
      render_schedule_confirmation_bar
    end
  end

  def render_mobile_data_screen
    main(class: SCREEN_CLASS, hidden: start_step != :data, data: { booking_step: "data", booking_steps_target: "data" }) do
      div(class: MAIN_CLASS) do
        div(class: DATA_HEADER_CLASS) do
          h1(class: TITLE_CLASS) { DATA_STEP }
          render_data_subtitle
        end
        render_data_card
      end
      render_data_confirmation_bar
    end
  end

  def render_data_subtitle
    span(class: DATA_SUBTITLE_CLASS) do
      plain "#{@service.name}#{SUMMARY_SEPARATOR}#{mobile_day_label}#{SUMMARY_SEPARATOR}"
      span(data: { slot_selector_target: "dataTime" }) { @selected_slot&.strftime("%H:%M") }
    end
  end

  def mobile_day_label
    day_label.sub(/\A./) { |char| char.downcase }
  end

  def render_days_off_hint
    p(class: HINT_CLASS, data: { days_off_hint: true }) { days_off_hint } if disabled_days.any?
  end

  def render_slot_taken_notice
    p(class: SLOT_TAKEN_NOTICE_CLASS, hidden: !@slot_taken, role: "status",
      data: { slot_taken_notice: true, slot_selector_target: "takenNotice" }) { SLOT_TAKEN_NOTICE }
  end

  def render_schedule_confirmation_bar
    div(class: CONFIRM_BAR_CLASS) do
      div(class: CONFIRM_SUMMARY_CLASS) do
        span(class: CONFIRM_NAME_CLASS, hidden: @selected_slot ? true : false,
          data: { summary_service: true, slot_selector_target: "summaryService" }) { @service.name }
        span(class: CONFIRM_NAME_CLASS, hidden: @selected_slot ? false : true,
          data: { summary_day: true, slot_selector_target: "summaryDay" }) { day_label }
        span(class: CONFIRM_PROMPT_CLASS, hidden: @selected_slot ? true : false,
          data: { summary_prompt: true, slot_selector_target: "prompt" }) { CHOOSE_TIME_PROMPT }
        span(class: CONFIRM_META_CLASS, hidden: @selected_slot ? false : true,
          data: { summary_meta: true, slot_selector_target: "summaryMeta" }) { render_schedule_meta }
      end
      render_schedule_confirm_button
    end
  end

  def render_schedule_meta
    span(data: { slot_selector_target: "time" }) { "#{@selected_slot.strftime("%H:%M")}#{SUMMARY_SEPARATOR}" if @selected_slot }
    plain price_label
  end

  def render_schedule_confirm_button
    button(type: @signed_in ? "submit" : "button", disabled: @selected_slot.nil?,
      class: [ CONFIRM_BUTTON_BASE_CLASS, CONFIRM_BUTTON_CLASS ], data: schedule_confirm_button_data) { schedule_confirm_label }
  end

  def schedule_confirm_button_data
    base = { confirm_bar: true, slot_selector_target: "submit", submit_lock_target: "button" }
    return base if @signed_in

    base.merge(action: "booking-steps#next")
  end

  def schedule_confirm_label
    @signed_in ? timed_confirm_label : CONTINUE_LABEL
  end

  def render_data_confirmation_bar
    div(class: CONFIRM_BAR_CLASS) do
      div(class: CONFIRM_SUMMARY_CLASS) do
        span(class: CONFIRM_NAME_CLASS) { @service.name }
        span(class: CONFIRM_META_CLASS) { "#{day_label}#{SUMMARY_SEPARATOR}#{price_label}" }
      end
      button(type: "submit", class: [ CONFIRM_BUTTON_BASE_CLASS, CONFIRM_BUTTON_CLASS ],
        data: { confirm_bar: true, slot_selector_target: "confirm", submit_lock_target: "button" }) { timed_confirm_label }
    end
  end

  def timed_confirm_label
    @selected_slot ? "#{CONFIRM_LABEL} #{@selected_slot.strftime("%H:%M")}" : CONFIRM_LABEL
  end

  def render_day_selector
    div(class: DAY_PANEL_CLASS) do
      render Components::DayStripOverflow.new(grid_from: :sm) { |strip| render_day_strip(strip) }
    end
  end

  def render_day_strip(strip)
    div(class: "#{SELECTOR_CLASS} #{strip.gutter}", data: {
      day_selector: true, controller: "day-selector",
      day_selector_selected_class: DAY_SELECTED_CLASS,
      day_selector_resting_class: DAY_FREE_CLASS,
      day_selector_weekday_resting_class: DAY_WEEKDAY_FREE_CLASS,
      frame_cache_target: "strip",
      **Components::DayStripOverflow::SCROLLER_DATA
    }) { @days.each { |date| render_day(date) } }
  end

  def render_day(date)
    @reasons[date] == :bookable ? render_bookable_day(date) : render_disabled_day(date)
  end

  def render_bookable_day(date)
    selected = date == @selected_day
    a(href: new_client_service_booking_path(@service, day: date.iso8601),
      class: [ DAY_BASE_CLASS, selected ? DAY_SELECTED_CLASS : DAY_FREE_CLASS ],
      data: { day: date.iso8601, day_selector_target: selected ? "selected" : nil, turbo: true, turbo_prefetch: "false",
              turbo_frame: Components::Client::Bookings::Grid::FRAME_ID, turbo_action: @embedded ? nil : "advance",
              day_label: day_label_for(date), action: "day-selector#mark slot-selector#resetDay" },
      aria_current: selected ? "date" : nil) do
      span(class: [ DAY_WEEKDAY_CLASS, (DAY_WEEKDAY_FREE_CLASS unless selected) ]) { Appointment::Labels::WEEKDAY_ABBR[date.wday].capitalize }
      span(class: embedded_class(DAY_NUMBER_CLASS, EMBEDDED_DAY_NUMBER_CLASS)) { date.strftime("%d") }
    end
  end

  def render_disabled_day(date)
    div(class: [ DAY_BASE_CLASS, DAY_DISABLED_CLASS ], data: { day: date.iso8601 }, aria_disabled: "true") do
      span(class: DAY_WEEKDAY_CLASS) { Appointment::Labels::WEEKDAY_ABBR[date.wday].capitalize }
      span(class: embedded_class(DAY_NUMBER_CLASS, EMBEDDED_DAY_NUMBER_CLASS)) { date.strftime("%d") }
    end
  end

  def disabled_days
    @days.reject { |date| @reasons[date] == :bookable }
  end

  def days_off_hint
    days = disabled_days
    days.one? ? Kernel.format(DAY_OFF_HINT, weekday: Appointment::Labels::WEEKDAY_NAMES[days.first.wday]) : DAYS_OFF_HINT
  end

  def render_unpublished
    p(class: UNPUBLISHED_CLASS) { UNPUBLISHED_MESSAGE }
  end

  def render_data_step
    render_step(3, DATA_STEP, hidden: @selected_slot.nil?, step_data: { slot_selector_target: "dataStep" }) { render_data_card }
  end

  def render_data_card
    div(class: DATA_CARD_CLASS, data: { booking_data_card: true }) do
      div(class: DATA_COLUMN_CLASS) do
        render Components::Client::GoogleButton.new(href: google_sign_in_href, variant: :booking)
        render_data_divider
        div(class: embedded_class(FIELDS_CLASS, EMBEDDED_FIELDS_CLASS)) do
          render_field(name: "name", caption: NAME_LABEL, placeholder: NAME_PLACEHOLDER, value: @client_name, errors: @name_errors)
          render_field(name: "phone", caption: PHONE_LABEL, placeholder: PHONE_PLACEHOLDER, value: @client_phone, errors: @phone_errors,
            inputmode: "tel", field_class: [ FIELD_CLASS, "autofill-white" ],
            data: { controller: "phone-format", action: "input->phone-format#format" })
        end
      end
    end
  end

  def render_data_divider
    div(class: DATA_DIVIDER_CLASS) do
      span(class: DATA_DIVIDER_LINE_CLASS)
      plain DATA_DIVIDER
      span(class: DATA_DIVIDER_LINE_CLASS)
    end
  end

  def google_sign_in_href = client_google_sign_in_path(service: @service.id, starts_at: @selected_slot&.iso8601)

  def render_field(name:, caption:, placeholder:, value:, errors:, inputmode: nil, field_class: FIELD_CLASS, data: {})
    error_id = "#{name}_error"
    div(class: FIELD_WRAPPER_CLASS, data: { field: name }) do
      label(class: FIELD_LABEL_CLASS) { caption }
      input(type: "text", id: name, name: name, value: value, placeholder: placeholder, inputmode: inputmode,
        aria_invalid: ("true" if errors.any?), aria_describedby: (error_id if errors.any?), class: field_class, data: data)
      render Components::Form::Errors.new(messages: errors, id: error_id, tone: :on_card)
    end
  end

  def render_embedded_confirmation_bar
    div(class: EMBEDDED_CONFIRM_BAR_CLASS) do
      div(class: EMBEDDED_CONFIRM_SUMMARY_CLASS) do
        span(class: CONFIRM_NAME_CLASS) { @service.name }
        span(class: CONFIRM_PROMPT_CLASS, hidden: @selected_slot ? true : false,
          data: { summary_prompt: true, slot_selector_target: "prompt" }) { CHOOSE_TIME_PROMPT }
        span(class: CONFIRM_META_CLASS, hidden: @selected_slot ? false : true,
          data: { summary: true, slot_selector_target: "summary" }) { render_summary }
      end
      button(type: "submit", disabled: @selected_slot.nil?,
        class: [ CONFIRM_BUTTON_BASE_CLASS, EMBEDDED_CONFIRM_BUTTON_CLASS ],
        data: { confirm_bar: true, slot_selector_target: "submit", submit_lock_target: "button" }) { CHOOSE_TIME_PROMPT }
    end
  end

  def render_summary
    span(data: { slot_selector_target: "day" }) { "#{day_label}#{SUMMARY_SEPARATOR}" }
    span(data: { slot_selector_target: "time" }) { "#{@selected_slot.strftime("%H:%M")}#{SUMMARY_SEPARATOR}" if @selected_slot }
    plain price_label
  end

  def day_label
    day_label_for(@selected_day)
  end

  def day_label_for(date)
    return "#{Appointment::Labels::WEEKDAY_ABBR[date.wday].capitalize} #{date.strftime("%d")}" if @embedded

    Appointment::Labels.day_label(date)
  end

  def price_label
    ::Service::Price.compact_label(@service.public_price_cents)
  end
end
