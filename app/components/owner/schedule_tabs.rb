class Components::Owner::ScheduleTabs < Components::Base
  WEEK_LABEL = "Minha semana".freeze
  EXCEPTIONS_LABEL = "Folgas e feriados".freeze
  PREVIEW_LABEL = "Prévia".freeze

  VARIANTS = {
    inline: {
      wrapper: "hidden flex-none gap-1.5 lg:flex",
      tab: "px-4 py-[9px]",
      resting: "border border-line bg-surface text-ink-muted"
    },
    bar: {
      wrapper: "flex gap-1.5 border-b border-line bg-surface px-5 py-3 lg:hidden",
      tab: "relative px-3.5 py-2 before:absolute before:inset-x-0 before:-inset-y-1.5 before:content-['']",
      resting: "bg-canvas text-ink-muted"
    }
  }.freeze
  TAB_CLASS = "rounded-full text-[13px] leading-[normal] font-bold".freeze
  CURRENT_CLASS = "bg-(--theme-accent) text-(--theme-on-accent)".freeze

  def initialize(current:, variant: :inline)
    @current = current
    @variant = variant
  end

  def view_template
    div(class: style.fetch(:wrapper), data: { schedule_tabs: @variant }) do
      render_tab(WEEK_LABEL, edit_owner_working_hours_path, @current == :week)
      render_tab(EXCEPTIONS_LABEL, owner_schedule_exceptions_path, @current == :exceptions)
      render_tab(PREVIEW_LABEL, owner_availability_path, @current == :preview)
    end
  end

  private

  def style = VARIANTS.fetch(@variant)

  def render_tab(label, href, current)
    a(href: href, aria_current: current ? "page" : nil,
      class: "#{TAB_CLASS} #{style.fetch(:tab)} #{current ? CURRENT_CLASS : style.fetch(:resting)}") { label }
  end
end
