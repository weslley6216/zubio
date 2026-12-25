class Components::Owner::Header < Components::Base
  AGENDA_LABEL = "Agenda".freeze
  SERVICES_LABEL = "Serviços".freeze
  WORKING_HOURS_LABEL = "Horários".freeze
  CLIENTS_LABEL = "Clientes".freeze
  SETTINGS_LABEL = "Configurações".freeze
  AGENDA_MENU_LABEL = "Minha agenda".freeze
  SIGN_OUT_LABEL = "Sair".freeze
  PANEL_SUBTITLE = "Painel".freeze

  TAB_CLASS = "inline-flex h-16 items-center px-3.5 text-[14px] leading-[normal] focus-visible:outline-(--on-panel-bar)".freeze
  TAB_CURRENT_CLASS = "-mb-px border-b-[3px] border-(--on-panel-bar) font-bold".freeze
  TAB_RESTING_CLASS = "font-bold text-ink-muted".freeze

  PILL_CLASS = "inline-flex min-h-11 items-center rounded-xl border-[1.5px] px-4 text-[14px] leading-[normal] font-extrabold focus-visible:outline-(--on-panel-bar)".freeze
  PILL_CURRENT_CLASS = "border-(--panel-mark)".freeze
  PILL_RESTING_CLASS = "border-line-strong".freeze

  IDENTITY_CLASS = "flex min-w-0 items-center gap-3 font-extrabold focus-visible:outline-(--on-panel-bar)".freeze
  IDENTITY_CURRENT_CLASS = "rounded-xl bg-(--theme-accent-soft) py-1.5 pr-3 pl-1.5".freeze

  def initialize(tenant:, branding:, current_section:, subtitle: PANEL_SUBTITLE)
    @tenant = tenant
    @branding = branding
    @current_section = current_section
    @subtitle = subtitle
  end

  def view_template
    header(class: "sticky top-0 z-20 bg-(--panel-bar) text-(--on-panel-bar) [border-bottom:var(--panel-bar-line)]", data: { owner_header: true, controller: "theme" }) do
      render_desktop_band
      render_mobile_bar
    end
  end

  private

  def render_desktop_band
    div(class: "hidden h-16 items-center gap-3 px-10 lg:flex", data: { owner_band: true }) do
      render_band_identity
      div(class: "mx-2.5 h-7 w-px flex-none bg-line-strong")
      nav(class: "flex grow gap-3") { nav_items.each { |label, href, current| render_tab(label, href, current) } }
      render Components::ThemeToggle.new(hidden_on_phone: false, tone: :panel)
      render_settings_pill
    end
  end

  def render_band_identity
    current = @current_section == :panel
    a(href: owner_panel_path, aria_current: current ? "page" : nil,
      class: [ IDENTITY_CLASS, (IDENTITY_CURRENT_CLASS if current) ]) do
      render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :band, tone: :panel)
      span(class: "truncate text-[16px] leading-[normal]") { @tenant.name }
    end
  end

  def render_tab(label, href, current)
    a(href: href, aria_current: current ? "page" : nil,
      class: "#{TAB_CLASS} #{current ? TAB_CURRENT_CLASS : TAB_RESTING_CLASS}") { label }
  end

  def render_settings_pill
    current = @current_section == :settings
    a(href: owner_settings_path, aria_current: current ? "page" : nil,
      class: "#{PILL_CLASS} #{current ? PILL_CURRENT_CLASS : PILL_RESTING_CLASS}") { SETTINGS_LABEL }
  end

  def render_mobile_bar
    div(class: "flex items-center gap-3 py-3.5 lg:hidden #{content_width}") do
      render_mobile_identity
      render Components::Owner::Menu.new(items: menu_items)
    end
  end

  def render_mobile_identity
    a(href: owner_panel_path, aria_current: @current_section == :panel ? "page" : nil,
      class: "-my-0.5 flex min-h-11 min-w-0 grow items-center gap-3 font-extrabold focus-visible:outline-(--on-panel-bar)") do
      render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :header, tone: :panel)
      span(class: "grid min-w-0 gap-px leading-[normal]") do
        span(class: "truncate text-[14px] tracking-[-0.01em]") { @tenant.name }
        span(class: "min-w-0 truncate text-[11px] font-normal text-ink-muted", data: { panel_subtitle: true }) { @subtitle }
      end
    end
  end

  def content_width = %i[agenda panel].include?(@current_section) ? Components::Owner::Panel::CONTENT_WIDE : Components::Owner::Panel::CONTENT

  def nav_items
    [
      [ AGENDA_LABEL, owner_appointments_path, @current_section == :agenda ],
      [ SERVICES_LABEL, owner_services_path, @current_section == :services ],
      [ WORKING_HOURS_LABEL, edit_owner_working_hours_path, @current_section == :working_hours ],
      [ CLIENTS_LABEL, owner_clients_path, @current_section == :clients ]
    ]
  end

  def menu_items
    [
      [ AGENDA_MENU_LABEL, owner_appointments_path, @current_section == :agenda, :calendar ],
      [ CLIENTS_LABEL, owner_clients_path, @current_section == :clients, :users ],
      [ SETTINGS_LABEL, owner_settings_path, @current_section == :settings, :settings ]
    ]
  end
end
