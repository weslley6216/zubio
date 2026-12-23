class Components::Owner::ScheduleTabs < Components::Base
  WEEK_LABEL = "Minha semana".freeze
  EXCEPTIONS_LABEL = "Folgas e feriados".freeze

  WRAPPER_CLASS = "hidden flex-none gap-1.5 lg:flex".freeze
  TAB_CLASS = "rounded-full px-4 py-[9px] text-[13px] leading-[normal] font-bold".freeze
  CURRENT_CLASS = "bg-brand-600 text-on-brand".freeze
  RESTING_CLASS = "border border-line bg-surface text-ink-muted".freeze

  def initialize(current:)
    @current = current
  end

  def view_template
    div(class: WRAPPER_CLASS, data: { schedule_tabs: true }) do
      render_tab(WEEK_LABEL, edit_owner_working_hours_path, @current == :week)
      render_tab(EXCEPTIONS_LABEL, owner_schedule_exceptions_path, @current == :exceptions)
    end
  end

  private

  def render_tab(label, href, current)
    a(href: href, aria_current: current ? "page" : nil,
      class: "#{TAB_CLASS} #{current ? CURRENT_CLASS : RESTING_CLASS}") { label }
  end
end
