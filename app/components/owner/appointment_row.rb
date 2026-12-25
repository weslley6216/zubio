class Components::Owner::AppointmentRow < Components::Base
  STATUS_BADGES = {
    "confirmed" => { label: "Confirmado", tone: :neutral },
    "cancelled" => { label: "Desmarcado", tone: :muted },
    "completed" => { label: "Concluído", tone: :success },
    "no_show" => { label: "Falta", tone: :danger }
  }.freeze
  ACTIVE_CLASS = "border border-line bg-surface lg:border-2 lg:border-(--theme-accent)".freeze
  RESTING_CLASS = "border border-line bg-surface shadow-[0_1px_2px_rgba(14,26,36,0.04)] lg:shadow-none".freeze
  OUT_OF_HOURS_LABEL = "Fora do expediente".freeze
  OUT_OF_HOURS_CLASS = "border border-danger bg-surface".freeze

  ROW_CLASS = "relative flex gap-3 rounded-xl px-4 py-3.5 leading-[normal] lg:items-center lg:px-[18px] lg:py-[15px]".freeze
  TIME_COLUMN_CLASS = "flex w-12 flex-none flex-col items-center lg:w-14 lg:items-start".freeze
  TEXT_COLUMN_CLASS = "flex min-w-0 flex-grow flex-col gap-1.5 lg:flex-row lg:items-center lg:justify-between lg:gap-3".freeze
  TAGS_CLASS = "flex flex-wrap items-center gap-1.5 lg:flex-none".freeze
  BADGE_CLASS = "rounded-full px-2 py-[3px] text-[10px] font-extrabold uppercase tracking-[0.04em] lg:px-[11px] lg:py-[5px] lg:text-[12px] lg:font-bold lg:normal-case lg:tracking-normal".freeze
  CONFIRMED_BADGE_CLASS = "bg-(--theme-accent-soft) text-(--theme-accent-ink) lg:border lg:border-line lg:bg-surface-2 lg:text-ink-muted".freeze
  PHONE_CLASS = "relative z-10 text-[12px] font-bold text-(--theme-accent-ink) lg:hidden".freeze

  def initialize(appointment:, selected: false, out_of_hours: false)
    @appointment = appointment
    @selected = selected
    @out_of_hours = out_of_hours
  end

  def view_template
    @appointment.cancelled? ? render_cancelled : render_active
  end

  private

  def render_active
    div(class: "#{ROW_CLASS} #{active_border_class}",
      data: { active_row_target: "row", appointment_id: @appointment.id, out_of_hours: (@out_of_hours ? "true" : nil) }) do
      div(class: TIME_COLUMN_CLASS) do
        span(class: "text-[16px] font-extrabold tabular-nums #{@out_of_hours ? 'text-danger' : 'text-ink'}") { @appointment.starts_at.strftime("%H:%M") }
        span(class: "text-[11px] tabular-nums text-ink-muted lg:text-[12px]") { ::Service::Duration.minutes_label(@appointment.service.duration_minutes) }
      end
      div(class: "w-px flex-none lg:h-9 #{@out_of_hours ? 'bg-danger' : 'bg-line'}")
      div(class: TEXT_COLUMN_CLASS) do
        div(class: "flex min-w-0 flex-col gap-1 lg:gap-0.5") do
          a(href: owner_appointment_path(@appointment),
            data: { turbo_frame: Components::Owner::AppointmentDetail::FRAME_ID, turbo_action: "advance", action: "active-row#select" },
            aria_current: (@selected ? "true" : nil),
            class: "text-[14px] font-bold text-ink after:absolute after:inset-0 after:content-[''] lg:text-[15px]") { @appointment.client.name }
          span(class: "text-[12px] text-ink-muted lg:text-[13px]") { @appointment.service.name }
        end
        div(class: TAGS_CLASS) do
          render_badge
          a(href: @appointment.client.tel_href, class: PHONE_CLASS) { @appointment.client.phone_display }
        end
      end
    end
  end

  def active_border_class = @out_of_hours ? OUT_OF_HOURS_CLASS : (@selected ? ACTIVE_CLASS : RESTING_CLASS)

  def render_badge
    badge = @out_of_hours ? { label: OUT_OF_HOURS_LABEL, tone: :danger } : STATUS_BADGES.fetch(@appointment.status)
    tone_class = badge.fetch(:tone) == :neutral ? CONFIRMED_BADGE_CLASS : Components::Badge::TONES.fetch(badge.fetch(:tone))

    span(class: [ BADGE_CLASS, tone_class ]) { badge.fetch(:label) }
  end

  def render_cancelled
    cancelled_badge = STATUS_BADGES.fetch("cancelled")

    div(class: "flex gap-3 rounded-xl border border-dashed border-line-strong bg-surface-2 px-4 py-3.5") do
      div(class: "flex w-12 flex-none flex-col items-center") do
        span(class: "text-[16px] font-extrabold leading-[1.2] tabular-nums text-ink-subtle line-through") { @appointment.starts_at.strftime("%H:%M") }
      end
      div(class: "w-px flex-none bg-line")
      div(class: "flex min-w-0 flex-grow flex-col gap-1") do
        span(class: "text-[14px] font-bold text-ink-subtle line-through") { @appointment.client.name }
        render Components::Badge.new(text: cancelled_badge.fetch(:label), tone: cancelled_badge.fetch(:tone))
      end
    end
  end
end
