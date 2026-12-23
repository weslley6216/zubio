class Components::Owner::AgendaDay < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag

  FRAME_ID = "agenda_day".freeze

  EMPTY_TITLE = "Nenhum agendamento neste dia.".freeze
  NEW_APPOINTMENT_LABEL = "Novo agendamento".freeze
  NEW_APPOINTMENT_CLASS = "flex min-h-[46px] w-full flex-none items-center justify-center gap-2 rounded-xl bg-brand-600 px-4 text-[15px] font-extrabold text-on-brand lg:w-auto".freeze
  NEW_APPOINTMENT_ICON_CLASS = "h-[18px] w-[18px] flex-none".freeze
  MAIN_CLASS = "#{Components::Owner::Panel::CONTENT_WIDE} grid content-start gap-3.5 py-5 lg:contents".freeze
  TITLE_ROW_CLASS = "flex flex-wrap items-center gap-x-2.5 gap-y-3.5 lg:col-start-1 lg:row-start-2 lg:px-10 lg:pt-8".freeze
  TITLE_CLASS = "min-w-0 flex-grow truncate text-[18px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink lg:text-[28px]".freeze
  BODY_CLASS = "grid content-start gap-3.5 lg:col-start-1 lg:row-start-4 lg:gap-5 lg:px-10 lg:pt-5 lg:pb-8".freeze
  DESKTOP_COUNT_CLASS = "hidden text-[11px] leading-[normal] font-bold uppercase tracking-[0.08em] tabular-nums text-ink-muted lg:block".freeze
  ASIDE_CLASS = "lg:col-start-2 lg:row-span-full lg:row-start-1 lg:border-l lg:border-line lg:bg-surface".freeze
  SKELETON_CLASS = "absolute inset-0 grid grid-rows-[repeat(auto-fill,68px)] auto-rows-[0px] gap-3.5 lg:grid-rows-[repeat(auto-fill,69px)] lg:gap-2.5 overflow-hidden".freeze
  SKELETON_ROW_CLASS = "flex h-full items-center gap-3 rounded-xl border border-line bg-surface px-4 lg:px-[18px] motion-safe:animate-pulse".freeze
  SKELETON_ROW_TIME_CLASS = "h-4 w-8 rounded bg-line-strong".freeze
  SKELETON_ROW_DURATION_CLASS = "h-2.5 w-6 rounded bg-line-strong".freeze
  SKELETON_ROW_TITLE_CLASS = "h-3.5 w-28 rounded bg-line-strong".freeze
  SKELETON_ROW_SUBTITLE_CLASS = "h-3 w-16 rounded bg-line-strong".freeze
  SKELETON_ROWS = 3

  def initialize(tenant:, branding:, day:, appointments:, out_of_hours: Set.new, selected: nil, selected_visit_number: nil, tenant_has_appointment: false)
    @tenant = tenant
    @branding = branding
    @day = day
    @appointments = appointments
    @out_of_hours = out_of_hours
    @selected = selected
    @selected_visit_number = selected_visit_number
    @tenant_has_appointment = tenant_has_appointment
  end

  def view_template
    turbo_frame_tag(FRAME_ID, class: "grid lg:contents",
      data: {
        controller: "active-row",
        active_row_active_class: Components::Owner::AppointmentRow::ACTIVE_CLASS,
        active_row_resting_class: Components::Owner::AppointmentRow::RESTING_CLASS,
        action: "frame-cache:revalidated->active-row#reconcile"
      }) do
      render_main
      render_aside
    end
  end

  private

  def render_main
    main(class: MAIN_CLASS) do
      render_title_row
      div(class: BODY_CLASS) do
        span(class: DESKTOP_COUNT_CLASS, data: { frame_content: true }) { count_label }
        div(class: "relative") do
          div(class: "grid gap-3.5", data: { frame_content: true }) do
            occupying.any? ? render_list : render_empty_state
            render_cancelled_group if cancelled.any?
            div(class: "lg:hidden") { render_share_link } if occupying.any?
          end
          render_rows_skeleton
        end
        render_install_invite
      end
    end
  end

  def render_rows_skeleton
    div(aria_hidden: "true", data: { skeleton: true }, class: SKELETON_CLASS) do
      SKELETON_ROWS.times { render_skeleton_row }
    end
  end

  def render_skeleton_row
    div(class: "min-h-0 overflow-hidden") do
      div(class: SKELETON_ROW_CLASS) do
        div(class: "flex w-12 flex-none flex-col items-center gap-1") do
          div(class: SKELETON_ROW_TIME_CLASS)
          div(class: SKELETON_ROW_DURATION_CLASS)
        end
        div(class: "h-9 w-px flex-none bg-line")
        div(class: "flex min-w-0 flex-grow flex-col gap-1.5") do
          div(class: SKELETON_ROW_TITLE_CLASS)
          div(class: SKELETON_ROW_SUBTITLE_CLASS)
        end
      end
    end
  end

  def render_aside
    aside(class: ASIDE_CLASS) do
      render Components::Owner::AppointmentDetailFrame.new(selected: @selected, selected_visit_number: @selected_visit_number)
    end
  end

  def render_title_row
    div(class: TITLE_ROW_CLASS) do
      h1(class: TITLE_CLASS, data: { frame_title: true }) { render Components::LongDate.new(date: @day) }
      span(class: "text-[13px] font-bold tabular-nums text-ink-muted lg:hidden", data: { frame_content: true }) { count_label }
      render_new_appointment_link
    end
  end

  def render_new_appointment_link
    a(href: new_owner_appointment_path, class: NEW_APPOINTMENT_CLASS) do
      render_plus_icon
      plain NEW_APPOINTMENT_LABEL
    end
  end

  def render_plus_icon
    render Components::Icon.new(:plus, stroke_width: "2.4", class: NEW_APPOINTMENT_ICON_CLASS)
  end

  def partitioned = @partitioned ||= @appointments.partition { |appointment| !appointment.cancelled? }
  def occupying = partitioned.first
  def cancelled = partitioned.last

  def count_label
    count = occupying.count
    "#{count} #{count == 1 ? 'atendimento' : 'atendimentos'}"
  end

  def cancelled_label
    count = cancelled.count
    "#{count} #{count == 1 ? 'desmarcado' : 'desmarcados'}"
  end

  def render_list
    div(class: "grid gap-3.5 lg:gap-2.5") do
      occupying.each { |appointment| render Components::Owner::AppointmentRow.new(appointment: appointment, selected: appointment == @selected, out_of_hours: @out_of_hours.include?(appointment)) }
    end
  end

  def render_cancelled_group
    details(class: "group", data: { preserve_open: true }) do
      summary(class: "flex min-h-[48px] cursor-pointer list-none items-center justify-between rounded-xl border border-dashed border-line-strong px-4 text-[13px] font-bold text-ink-muted [&::-webkit-details-marker]:hidden") do
        span { cancelled_label }
        render Components::Icon.new(:chevron_down, stroke_width: "2.6", class: "h-4 w-4 flex-none text-ink-muted transition-transform group-open:rotate-180")
      end
      div(class: "mt-2.5 grid gap-2.5") do
        cancelled.each { |appointment| render Components::Owner::AppointmentRow.new(appointment: appointment) }
      end
    end
  end

  def render_empty_state
    div(class: "grid gap-3.5") do
      div(class: "grid justify-items-center gap-2 rounded-xl border border-dashed border-line-strong bg-surface px-4 py-5 text-center") do
        render_calendar_icon
        p(class: "text-sm font-bold text-ink") { EMPTY_TITLE }
      end
      render_share_link(helper: Components::Owner::ShareLink::HELPER)
    end
  end

  def render_share_link(helper: nil)
    render Components::Owner::ShareLink.new(host: @tenant.canonical_host, name: @tenant.name, label: Components::Owner::ShareLink::LABEL, helper: helper)
  end

  def render_calendar_icon
    render Components::Icon.new(:calendar, class: "h-7 w-7 text-ink-subtle")
  end

  def render_install_invite
    render Components::InstallInvite.for_owner(
      name: @tenant.name, icon: owner_invite_icon_src, initial: @tenant.initial,
      require_visit: !@tenant_has_appointment, mark_visit: true
    )
  end

  def owner_invite_icon_src
    return unless @branding.has_owner_badge?

    owner_app_icon_path(size: 192, purpose: "any", v: @branding.owner_icon_digest)
  end
end
