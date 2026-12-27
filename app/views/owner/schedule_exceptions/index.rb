class Views::Owner::ScheduleExceptions::Index < Views::Base
  include Components::Form::Styles
  include Phlex::Rails::Helpers::ButtonTo

  TITLE = "Dias diferentes do normal".freeze
  SUBTITLE = "Nesses dias sua agenda não oferece o horário de sempre.".freeze
  CARD_TITLE = "Registrar exceção".freeze
  DATE_LABEL = "Data".freeze
  ATTENDS_LABEL = "Atendo neste dia".freeze
  OPENS_LABEL = "Abre".freeze
  CLOSES_LABEL = "Fecha".freeze
  REASON_LABEL = "Motivo · opcional".freeze
  REASON_PLACEHOLDER = "Feriado, viagem, médico…".freeze
  SUBMIT_LABEL = "Registrar".freeze
  CLOSED_LABEL = "Fechado".freeze
  REDUCED_LABEL = "Horário reduzido".freeze
  REMOVE_LABEL = "Remover".freeze
  UPCOMING_LABEL = "Próximas".freeze
  WINDOW_JOINER = "às".freeze
  EMPTY_TITLE = "Nenhuma folga por vir".freeze
  EMPTY_BODY = "Registre a primeira data em que você não atende ou atende diferente.".freeze
  MONTHS = %w[jan fev mar abr mai jun jul ago set out nov dez].freeze

  PAGE_CLASS = "#{Components::Owner::Panel::CONTENT} grid gap-4 py-5 lg:gap-6 lg:py-8".freeze
  HEADING_ROW_CLASS = "lg:flex lg:items-end lg:gap-4".freeze
  HEADING_TEXT_CLASS = "lg:grid lg:grow lg:gap-1".freeze
  HEADING_CLASS = "text-[22px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink lg:text-[28px]".freeze
  SUBTITLE_CLASS = "mt-1 text-[13px] leading-[normal] text-ink-muted lg:mt-0 lg:text-[14px]".freeze
  GRID_CLASS = "grid gap-4 lg:grid-cols-[400px_minmax(0,1fr)] lg:items-start lg:gap-6".freeze
  RIGHT_CLASS = "grid gap-4".freeze
  NOTICE_WRAP_CLASS = "lg:order-first".freeze
  CARD_TITLE_CLASS = "hidden text-[17px] leading-[normal] font-extrabold text-ink lg:block".freeze
  FORM_CLASS = "grid gap-3 rounded-xl border border-line bg-surface p-4 shadow-[0_1px_2px_rgba(14,26,36,0.04)] lg:gap-4 lg:rounded-2xl lg:p-6".freeze
  FIELD_CLASS = "grid gap-1.5".freeze
  CONTROL_CLASS = "h-[46px] w-full min-w-0 rounded-lg border border-line-strong bg-surface px-3 text-base leading-[normal] font-bold tabular-nums text-ink placeholder:font-normal placeholder:text-ink-subtle lg:rounded-[10px] lg:px-3.5 #{REFUSED}".freeze
  SUBMIT_CLASS = "h-12 w-full cursor-pointer rounded-[10px] bg-(--theme-accent) text-[15px] leading-[normal] font-extrabold text-(--theme-on-accent) lg:h-11 lg:text-[14px] lg:font-bold".freeze
  FIELD_LABEL_CLASS = "text-[11px] leading-[normal] font-bold uppercase tracking-[0.06em] text-ink-muted lg:tracking-[0.08em]".freeze
  ATTENDS_ROW_CLASS = "flex items-center justify-between gap-3 rounded-lg border border-line bg-surface-2 px-3.5 py-3 lg:rounded-[10px]".freeze
  ATTENDS_TEXT_CLASS = "text-[14px] leading-[normal] font-bold text-ink".freeze
  WINDOW_CLASS = "hidden grid-cols-2 gap-2 group-has-checked:grid".freeze
  UPCOMING_CLASS = "grid gap-2.5 lg:gap-4 lg:rounded-2xl lg:border lg:border-line lg:bg-surface lg:p-6 lg:shadow-[0_1px_2px_rgba(14,26,36,0.04)]".freeze
  UPCOMING_LABEL_CLASS = "#{SECTION_LABEL} leading-[normal] text-ink-muted".freeze
  LIST_CLASS = "grid gap-2.5".freeze
  ROW_CLASS = "flex items-center gap-3 rounded-xl border border-line bg-surface px-4 py-3.5 lg:gap-4 lg:px-[18px]".freeze
  DATE_BLOCK_CLASS = "grid w-11 flex-none justify-items-center".freeze
  DAY_CLASS = "text-[19px] font-extrabold leading-[1.1] tabular-nums text-ink lg:text-[20px]".freeze
  MONTH_CLASS = "text-[10px] leading-[normal] font-bold uppercase tracking-[0.06em] text-ink-muted".freeze
  DETAIL_CLASS = "grid min-w-0 flex-1 gap-[3px] lg:gap-1".freeze
  BADGE_CLASS = "justify-self-start rounded-full px-2 py-[3px] text-[10px] leading-[normal] font-extrabold uppercase tracking-[0.04em] whitespace-nowrap lg:px-2.5 lg:py-1 lg:text-[11px] lg:normal-case lg:tracking-normal".freeze
  MUTED_BADGE_CLASS = "bg-surface-3 text-ink-muted".freeze
  REDUCED_BADGE_CLASS = "bg-(--theme-accent-soft) text-(--theme-accent-ink)".freeze
  REASON_CLASS = "text-[13px] leading-[normal] text-ink-muted".freeze
  WINDOW_TEXT_CLASS = "text-[13px] leading-[normal] font-bold tabular-nums text-ink".freeze
  REMOVE_CLASS = "grid h-11 w-11 flex-none cursor-pointer place-items-center rounded-lg border border-line bg-surface text-danger hover:bg-surface-2 lg:h-10 lg:w-10 lg:rounded-[9px]".freeze
  EMPTY_CLASS = "grid gap-2 rounded-xl border border-line bg-surface p-6 lg:rounded-2xl lg:shadow-[0_1px_2px_rgba(14,26,36,0.04)]".freeze
  EMPTY_TITLE_CLASS = "text-lg font-bold text-ink".freeze
  EMPTY_BODY_CLASS = "text-sm text-ink-muted".freeze

  def initialize(tenant:, branding:, exceptions:, exception:, conflicts:, current_section:, subtitle:)
    @tenant = tenant
    @branding = branding
    @exceptions = exceptions
    @exception = exception
    @conflicts = conflicts
    @current_section = current_section
    @subtitle = subtitle
  end

  def view_template
    render Views::Layouts::Application.new(title: "#{TITLE} · #{@tenant.name}", branding: @branding, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::Owner::ScheduleTabs.new(current: :exceptions, variant: :bar)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: PAGE_CLASS) do
        render_heading
        div(class: GRID_CLASS) do
          render_form
          div(class: RIGHT_CLASS) do
            @exceptions.empty? ? render_empty_state : render_list
            render_notice if @conflicts.any?
          end
        end
      end
    end
  end

  private

  def render_heading
    div(class: HEADING_ROW_CLASS) do
      div(class: HEADING_TEXT_CLASS) do
        h1(class: HEADING_CLASS) { TITLE }
        p(class: SUBTITLE_CLASS) { SUBTITLE }
      end
      render Components::Owner::ScheduleTabs.new(current: :exceptions)
    end
  end

  def render_notice
    div(class: NOTICE_WRAP_CLASS) { render Components::Owner::OutsideHoursNotice.new(conflicts: @conflicts) }
  end

  def render_form
    form_with(url: owner_schedule_exceptions_path, class: FORM_CLASS, data: { controller: "field-errors" }) do |form|
      span(class: CARD_TITLE_CLASS, data: { card_title: true }) { CARD_TITLE }
      render_date_field
      render_attendance
      render_reason_field
      form.submit(SUBMIT_LABEL, class: SUBMIT_CLASS)
    end
  end

  def render_date_field
    errors = @exception.errors[:occurs_on]
    div(class: FIELD_CLASS) do
      label(for: "schedule_exception_occurs_on", class: FIELD_LABEL_CLASS) { DATE_LABEL }
      input(type: "date", id: "schedule_exception_occurs_on", name: "schedule_exception[occurs_on]",
        value: @exception.occurs_on&.iso8601, min: Date.current.iso8601,
        aria_invalid: ("true" if errors.any?), aria_describedby: ("schedule_exception_occurs_on_error" if errors.any?), class: CONTROL_CLASS)
      render Components::Form::Errors.new(messages: errors, id: "schedule_exception_occurs_on_error", stacked: true)
    end
  end

  def render_attendance
    div(class: "group grid gap-3") do
      div(class: ATTENDS_ROW_CLASS) do
        span(class: ATTENDS_TEXT_CLASS) { ATTENDS_LABEL }
        render Components::Toggle.new(name: "schedule_exception[attends]", value: "1",
          checked: attending?, id: "schedule_exception_attends")
      end
      div(class: WINDOW_CLASS) do
        render_time_field("opens_at", OPENS_LABEL, @exception.opens_at)
        render_time_field("closes_at", CLOSES_LABEL, @exception.closes_at)
      end
      render Components::Form::Errors.new(messages: window_errors, id: "schedule_exception_window_error", stacked: true)
    end
  end

  def window_errors = @exception.errors[:opens_at] + @exception.errors[:closes_at]

  def render_time_field(key, label_text, value)
    input(type: "time", name: "schedule_exception[#{key}]", value: value&.strftime("%H:%M"),
      aria_label: label_text, step: HourWindow::MINUTE_STEP * 60,
      aria_invalid: ("true" if window_errors.any?), aria_describedby: ("schedule_exception_window_error" if window_errors.any?), class: CONTROL_CLASS)
  end

  def render_reason_field
    div(class: FIELD_CLASS) do
      label(for: "schedule_exception_reason", class: FIELD_LABEL_CLASS) { REASON_LABEL }
      input(type: "text", id: "schedule_exception_reason", name: "schedule_exception[reason]",
        value: @exception.reason, placeholder: REASON_PLACEHOLDER, class: CONTROL_CLASS)
    end
  end

  def render_list
    section(class: UPCOMING_CLASS, data: { exceptions: true }) do
      span(class: UPCOMING_LABEL_CLASS) { UPCOMING_LABEL }
      ul(class: LIST_CLASS) do
        @exceptions.each { |exception| render_row(exception) }
      end
    end
  end

  def render_row(exception)
    li(class: ROW_CLASS, data: { exception: exception.id }) do
      render_date_block(exception)
      render_detail(exception)
      render_remove(exception)
    end
  end

  def render_date_block(exception)
    div(class: DATE_BLOCK_CLASS) do
      span(class: DAY_CLASS) { exception.occurs_on.strftime("%d") }
      span(class: MONTH_CLASS) { MONTHS[exception.occurs_on.month - 1] }
    end
  end

  def render_badge(exception)
    label, tone_class = exception.closed? ? [ CLOSED_LABEL, MUTED_BADGE_CLASS ] : [ REDUCED_LABEL, REDUCED_BADGE_CLASS ]
    span(class: "#{BADGE_CLASS} #{tone_class}", data: { badge: true }) { label }
  end

  def render_detail(exception)
    div(class: DETAIL_CLASS, data: { detail: true }) do
      render_badge(exception)
      if exception.closed?
        span(class: REASON_CLASS, data: { reason: true }) { exception.reason } if exception.reason.present?
      else
        span(class: WINDOW_TEXT_CLASS, data: { window: true }) { window_label(exception) }
      end
    end
  end

  def render_remove(exception)
    button_to(owner_schedule_exception_path(exception), method: :delete, class: REMOVE_CLASS, aria: { label: REMOVE_LABEL }) do
      render Components::Icon.new(:trash, class: "h-[17px] w-[17px]")
    end
  end

  def render_empty_state
    div(class: EMPTY_CLASS, data: { empty: true }) do
      h2(class: EMPTY_TITLE_CLASS) { EMPTY_TITLE }
      p(class: EMPTY_BODY_CLASS) { EMPTY_BODY }
    end
  end

  def attending? = @exception.closed == false

  def window_label(exception) = "#{exception.opens_at.strftime('%H:%M')} #{WINDOW_JOINER} #{exception.closes_at.strftime('%H:%M')}"
end
