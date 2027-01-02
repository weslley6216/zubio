class Views::Owner::WorkingHours::Edit < Views::Base
  TITLE = "Quando eu atendo".freeze
  SUBTITLE = "Vale para toda semana. Feriado e folga você marca em Folgas e feriados.".freeze
  INVITE = "Você ainda não declarou seu expediente. Ligue os dias em que atende.".freeze
  SUBMIT_LABEL = "Salvar minha semana".freeze
  SUBMIT_NOTE = "Salva a semana inteira de uma vez. Se algum dia estiver errado, nada é gravado.".freeze
  CLOSED_SUFFIX = "Não atendo".freeze
  BREAK_LABEL = "Intervalo".freeze
  ADD_BREAK_LABEL = "Intervalo".freeze
  COPY_LABEL = "Copiar para todos os dias".freeze
  REMOVE_BREAK_LABEL = "Tirar o intervalo".freeze
  OPENS_LABEL = Components::Owner::WorkingHours::Fields::OPENS_LABEL
  CLOSES_LABEL = Components::Owner::WorkingHours::Fields::CLOSES_LABEL
  BREAK_STARTS_LABEL = Components::Owner::WorkingHours::Fields::BREAK_STARTS_LABEL
  BREAK_ENDS_LABEL = Components::Owner::WorkingHours::Fields::BREAK_ENDS_LABEL
  JOINER = Components::Owner::WorkingHours::Fields::RANGE_JOINER

  PAGE_CLASS = "#{Components::Owner::FormCard::PAGE_CLASS} lg:flex lg:flex-col lg:gap-6 lg:py-8".freeze
  TITLE_CLASS = "mt-1 text-[22px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink lg:mt-0 lg:text-[28px]".freeze
  SUBTITLE_CLASS = "mt-1 text-[13px] leading-[normal] text-ink-muted lg:mt-0 lg:text-[14px]".freeze
  DAYS_CLASS = "grid min-w-0 gap-2.5 lg:gap-0 lg:overflow-hidden lg:rounded-2xl lg:border lg:border-line lg:bg-surface".freeze
  DAY_CLASS = "group grid min-w-0 gap-2.5 rounded-xl border bg-surface px-4 py-3.5 lg:grid-cols-[130px_64px_minmax(0,1fr)] lg:items-center lg:gap-4 lg:rounded-none lg:border-0 lg:border-line lg:px-5".freeze
  DAY_DIVIDER_CLASS = "lg:border-b".freeze
  DAY_REFUSED_CLASS = "border-danger-line lg:bg-danger-soft".freeze
  DAY_ORDER_CLASSES = %w[lg:order-1 lg:order-2 lg:order-3 lg:order-4 lg:order-5 lg:order-6 lg:order-7].freeze
  NAME_CLASS = "grow text-[14px] font-extrabold leading-[normal] text-ink lg:text-[15px] lg:text-ink-subtle lg:group-has-checked:text-ink".freeze
  TOGGLE_TRACK_CLASS = "relative inline-flex h-8 w-[52px] flex-none cursor-pointer items-start rounded-full bg-line p-[3px] outline-offset-2 outline-(--theme-accent-vivid) group-has-checked:bg-(--theme-accent) group-has-[[type=checkbox]:focus-visible]:outline-2".freeze
  TOGGLE_THUMB_CLASS = "h-5 w-5 rounded-full bg-white shadow-[0_1px_2px_rgba(14,26,36,0.2)] transition-transform group-has-checked:translate-x-[26px]".freeze
  FIELDS_CLASS = "hidden min-w-0 gap-2.5 max-lg:group-has-checked:grid lg:flex-wrap lg:items-center lg:gap-x-5 lg:gap-y-2.5 lg:group-has-checked:flex".freeze
  DIVIDER_CLASS = "hidden h-7 w-px flex-none bg-line min-[1080px]:block".freeze
  CLOSED_DAY_CLASS = "hidden text-[14px] font-semibold leading-[normal] text-ink-subtle lg:block lg:group-has-checked:hidden".freeze
  ROW_CLASS = "flex min-w-0 items-center gap-2 lg:gap-2.5".freeze
  FIELD_CLASS = "min-h-[46px] min-w-0 grow rounded-lg bg-surface px-3 text-base leading-[normal] font-bold tabular-nums text-ink [&::-webkit-calendar-picker-indicator]:hidden lg:w-[122px] lg:flex-none lg:grow-0 lg:text-center lg:[&::-webkit-datetime-edit]:mx-auto lg:[&::-webkit-datetime-edit]:flex-none border border-line-strong #{Components::Form::Styles::REFUSED}".freeze
  JOINER_CLASS = "text-[13px] leading-[normal] text-ink-muted".freeze
  SPACER_CLASS = "w-11 flex-none lg:hidden".freeze
  BREAK_CLASS = "grid min-w-0 gap-1.5 lg:[&:not(.hidden)]:flex lg:items-center lg:gap-2.5".freeze
  BREAK_LABEL_CLASS = "text-[11px] font-bold uppercase tracking-[0.06em] leading-[normal] text-ink-muted lg:text-[13px] lg:normal-case lg:tracking-normal".freeze
  REMOVE_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-lg border border-line bg-surface lg:h-10 lg:w-10".freeze
  ADD_CLASS = "hidden min-h-10 items-center gap-1.5 self-start justify-self-start rounded-lg border border-dashed border-(--theme-accent) bg-surface px-3 text-[13px] leading-[normal] font-bold text-(--theme-accent-ink) lg:self-center".freeze
  COPY_CLASS = "hidden min-h-10 items-center gap-1.5 self-start justify-self-start px-1 text-[13px] leading-[normal] font-bold text-(--theme-accent-ink) lg:ml-auto".freeze
  ERROR_CLASS = "flex items-center gap-1.5 text-[12px] font-semibold leading-[normal] text-danger lg:basis-full lg:text-[13px]".freeze
  GROUP_CLASS = "w-full min-w-0 rounded-xl border border-line bg-surface lg:contents lg:[&::details-content]:contents".freeze
  SUMMARY_CLASS = "flex min-h-11 cursor-pointer list-none items-center gap-3 px-4 py-3.5 [&::-webkit-details-marker]:hidden lg:hidden".freeze
  SUMMARY_NAMES_CLASS = "grow text-[14px] font-bold leading-[normal] text-ink-subtle".freeze
  SUMMARY_SUFFIX_CLASS = "flex-none whitespace-nowrap text-[12px] font-semibold leading-[normal] text-ink-subtle".freeze
  GROUP_BODY_CLASS = "grid min-w-0 gap-2.5 px-4 pb-4 lg:contents".freeze
  FOOTER_CLASS = "mt-1 grid gap-3.5 lg:mt-0 lg:flex lg:items-center lg:gap-4".freeze
  SUBMIT_CLASS = "h-12 w-full cursor-pointer rounded-[10px] bg-(--theme-accent) text-[15px] leading-[normal] font-extrabold text-(--theme-on-accent) lg:h-11 lg:w-auto lg:flex-none lg:px-[18px] lg:text-[14px] lg:font-bold".freeze
  NOTE_CLASS = "text-center text-[12px] leading-[normal] text-ink-muted lg:order-first lg:grow lg:text-left lg:text-[13px]".freeze
  NOTICE_WRAP_CLASS = "mt-3.5 lg:mt-0".freeze
  INVITE_CLASS = "mt-3 rounded-lg border border-line bg-surface-2 p-3 text-sm text-ink-muted".freeze

  def initialize(tenant:, branding:, schedule:, conflicts:, current_section:, subtitle:)
    @tenant = tenant
    @branding = branding
    @schedule = schedule
    @conflicts = conflicts
    @subtitle = subtitle
    @current_section = current_section
  end

  def view_template
    render Views::Layouts::Application.new(title: "#{TITLE} · #{@tenant.name}", branding: @branding, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::Owner::SectionTabs.new(current_section: @current_section)
      render Components::Owner::ScheduleTabs.new(current: :week, variant: :bar)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: PAGE_CLASS) do
        render_heading
        render_notice if @conflicts.any?
        render_invite unless @schedule.any_marked?
        form_with(url: owner_working_hours_path, method: :patch, class: "mt-3.5 grid min-w-0 gap-2.5 lg:mt-0 lg:gap-6", data: { controller: "working-week field-errors" }) do |form|
          div(class: DAYS_CLASS, data: { working_week_target: "week" }) do
            render_closed_group
            open_weekdays.each_with_index { |weekday, position| render_day(weekday, first_open: position.zero?) }
          end
          div(class: FOOTER_CLASS) do
            form.submit(SUBMIT_LABEL, class: SUBMIT_CLASS)
            p(class: NOTE_CLASS) { SUBMIT_NOTE }
          end
        end
      end
    end
  end

  private

  def open_weekdays = WorkingHour::WEEKDAYS.select { |weekday| @schedule.marked?(weekday) }

  def closed_weekdays = WorkingHour::WEEKDAYS.reject { |weekday| @schedule.marked?(weekday) }

  def toggle_id(weekday) = "working_hours_active_#{weekday}"

  def render_heading
    div(class: "lg:flex lg:items-end lg:gap-4") do
      div(class: "lg:grid lg:grow lg:gap-1") do
        h1(class: TITLE_CLASS) { TITLE }
        p(class: SUBTITLE_CLASS) { SUBTITLE }
      end
      render Components::Owner::ScheduleTabs.new(current: :week)
    end
  end

  def render_notice
    div(class: NOTICE_WRAP_CLASS) { render Components::Owner::OutsideHoursNotice.new(conflicts: @conflicts) }
  end

  def render_invite
    div(data: { invite: true }, class: INVITE_CLASS) { INVITE }
  end

  def render_closed_group
    return if closed_weekdays.empty?

    details(class: GROUP_CLASS, data: { closed_days: true }) do
      summary(class: SUMMARY_CLASS) do
        span(class: SUMMARY_NAMES_CLASS) { closed_days_sentence }
        span(class: SUMMARY_SUFFIX_CLASS) { CLOSED_SUFFIX }
      end
      div(class: GROUP_BODY_CLASS, data: { working_week_target: "closedGroup" }) do
        closed_weekdays.each { |weekday| render_day(weekday, first_open: false, target: "closedDay") }
      end
    end
  end

  def closed_days_sentence
    labels = closed_weekdays.map { |weekday| WorkingHour::WEEKDAY_LABELS[weekday] }
    [ labels.first, *labels.drop(1).map(&:downcase) ].to_sentence(words_connector: ", ", two_words_connector: " e ", last_word_connector: " e ")
  end

  def render_day(weekday, first_open:, target: nil)
    section(data: { day: weekday, working_week_target: target }, class: day_class(weekday)) do
      input(type: "checkbox", id: toggle_id(weekday), name: "working_hours[#{weekday}][active]", value: "1",
        checked: @schedule.marked?(weekday), aria_label: WorkingHour::WEEKDAY_LABELS[weekday], class: "peer sr-only")
      render_header_row(weekday)
      div(class: FIELDS_CLASS, data: { day_fields: true }) do
        render_hours_row(weekday)
        div(class: DIVIDER_CLASS)
        render_break_block(weekday)
        render_copy_button if first_open
        render Components::Form::Errors.new(messages: @schedule.errors_for(weekday), id: error_id(weekday), class_name: ERROR_CLASS)
      end
      span(class: CLOSED_DAY_CLASS, data: { closed_label: true }) { CLOSED_SUFFIX }
    end
  end

  def day_class(weekday)
    [
      DAY_CLASS,
      DAY_ORDER_CLASSES[weekday],
      (DAY_DIVIDER_CLASS unless weekday == WorkingHour::WEEKDAYS.last),
      @schedule.errors_for(weekday).any? ? DAY_REFUSED_CLASS : "border-line"
    ].compact.join(" ")
  end

  def render_header_row(weekday)
    div(class: "flex items-center gap-3 lg:contents") do
      span(class: NAME_CLASS) { WorkingHour::WEEKDAY_LABELS[weekday] }
      label(for: toggle_id(weekday), class: TOGGLE_TRACK_CLASS) { span(class: TOGGLE_THUMB_CLASS) }
    end
  end

  def render_hours_row(weekday)
    div(class: ROW_CLASS) do
      render_time_field(weekday, "opens_at", hours_value(weekday, "opens_at", WeeklySchedule::DEFAULT_OPENS_AT), OPENS_LABEL, @schedule.hours_rejected?(weekday))
      span(class: JOINER_CLASS) { JOINER }
      render_time_field(weekday, "closes_at", hours_value(weekday, "closes_at", WeeklySchedule::DEFAULT_CLOSES_AT), CLOSES_LABEL, @schedule.hours_rejected?(weekday))
      div(class: SPACER_CLASS)
    end
  end

  def render_break_block(weekday)
    div(class: BREAK_CLASS, data: { break: true }) do
      span(class: BREAK_LABEL_CLASS) { BREAK_LABEL }
      div(class: ROW_CLASS) do
        render_time_field(weekday, "break_starts_at", @schedule.break_starts_at(weekday), BREAK_STARTS_LABEL, @schedule.break_rejected?(weekday))
        span(class: JOINER_CLASS) { JOINER }
        render_time_field(weekday, "break_ends_at", @schedule.break_ends_at(weekday), BREAK_ENDS_LABEL, @schedule.break_rejected?(weekday))
        render_remove_break_button
      end
    end
    render_add_break_button
  end

  def render_time_field(weekday, key, value, label_text, guilty)
    input(type: "time", name: "working_hours[#{weekday}][#{key}]", value: value, aria_label: label_text,
      step: WorkingHour::MINUTE_STEP * 60, data: { field: key },
      aria_invalid: ("true" if guilty), aria_describedby: (error_id(weekday) if guilty), class: FIELD_CLASS)
  end

  def error_id(weekday) = "working_hours_#{weekday}_error"

  def render_remove_break_button
    button(type: "button", aria_label: REMOVE_BREAK_LABEL, class: REMOVE_CLASS, data: { action: "working-week#removeBreak" }) do
      render Components::Icon.new(:minus, stroke_width: "2.2", class: "h-[17px] w-[17px] text-danger")
    end
  end

  def render_add_break_button
    button(type: "button", class: "flex #{ADD_CLASS}", data: { add_break: true, action: "working-week#addBreak" }) do
      render Components::Icon.new(:plus, stroke_width: "2.4", class: "h-[15px] w-[15px]")
      plain ADD_BREAK_LABEL
    end
  end

  def render_copy_button
    button(type: "button", class: "flex #{COPY_CLASS}", data: { copy: true, action: "working-week#copyToAll" }) do
      render Components::Icon.new(:copy, stroke_width: "2.2", class: "h-[15px] w-[15px]")
      plain COPY_LABEL
    end
  end

  def hours_value(weekday, key, fallback)
    @schedule.marked?(weekday) ? @schedule.public_send(key, weekday) : fallback
  end
end
