class Components::Owner::SectionTabs < Components::Base
  PANEL_LABEL = "Painel".freeze
  SERVICES_LABEL = "Serviços".freeze
  WORKING_HOURS_LABEL = "Horários".freeze
  BRAND_LABEL = "Marca".freeze

  WRAPPER_CLASS = "flex gap-1 border-b border-line bg-surface px-5 lg:hidden".freeze
  TAB_CLASS = "inline-flex min-h-11 items-center text-[13px] leading-[normal]".freeze
  FIRST_PADDING = "px-1".freeze
  RESTING_PADDING = "px-2".freeze
  CURRENT_PADDING = "px-3".freeze
  RESTING_CLASS = "font-bold text-ink-muted".freeze
  CURRENT_CLASS = "-mb-px border-b-2 border-(--theme-accent) font-extrabold text-(--theme-accent-ink)".freeze

  def initialize(current_section:)
    @current_section = current_section
  end

  def view_template
    div(class: WRAPPER_CLASS, data: { section_tabs: true }) do
      render_tab(PANEL_LABEL, owner_panel_path, :panel, FIRST_PADDING)
      render_tab(SERVICES_LABEL, owner_services_path, :services, RESTING_PADDING)
      render_tab(WORKING_HOURS_LABEL, edit_owner_working_hours_path, :working_hours, RESTING_PADDING)
      render_tab(BRAND_LABEL, owner_settings_path, :settings, RESTING_PADDING)
    end
  end

  private

  def render_tab(label, href, section, resting_padding)
    current = @current_section == section
    a(href: href, aria_current: current ? "page" : nil,
      class: "#{TAB_CLASS} #{current ? CURRENT_PADDING : resting_padding} #{current ? CURRENT_CLASS : RESTING_CLASS}") { label }
  end
end
