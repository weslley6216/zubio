class Views::Owner::Panel::Show < Views::Base
  MAIN_CLASS = "#{Components::Owner::Panel::CONTENT_WIDE} grid gap-4 py-5 lg:max-w-[1280px] lg:gap-6 lg:px-10 lg:py-8".freeze
  GREETING_CLASS = "grid gap-1".freeze
  HEADING_CLASS = "text-[24px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink lg:text-[28px]".freeze
  SUBTITLE_CLASS = "text-sm leading-[normal] text-ink-muted".freeze
  COLUMNS_CLASS = "grid gap-4 lg:grid-cols-[minmax(0,1.25fr)_minmax(0,1fr)] lg:items-start lg:gap-6".freeze

  def initialize(tenant:, branding:, owner_name:, host:, appointments:, out_of_hours:, tenant_has_appointment:)
    @tenant = tenant
    @branding = branding
    @owner_name = owner_name
    @host = host
    @appointments = appointments
    @out_of_hours = out_of_hours
    @tenant_has_appointment = tenant_has_appointment
  end

  def view_template
    render Views::Layouts::Application.new(title: "Painel · #{@tenant.name}", branding: @branding, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: :panel)
      main(class: MAIN_CLASS) do
        render_greeting
        render_columns
        render_install_invite
      end
    end
  end

  private

  def render_greeting
    div(class: GREETING_CLASS) do
      h1(class: HEADING_CLASS) { "Olá, #{@owner_name}" }
      p(class: SUBTITLE_CLASS) { "Este é o painel de #{@tenant.name}." }
    end
  end

  def render_columns
    div(class: COLUMNS_CLASS) do
      render_share_link
      div(class: "hidden lg:block") { render_today_card }
    end
  end

  def render_share_link
    render Components::Owner::ShareLink.new(
      host: @host, name: @tenant.name,
      label: Components::Owner::ShareLink::LABEL, helper: Components::Owner::ShareLink::HELPER,
      variant: :panel
    )
  end

  def render_today_card
    render Components::Owner::TodayCard.new(
      day: Date.current, appointments: @appointments, out_of_hours: @out_of_hours,
      agenda_path: owner_appointments_path(day: Date.current.iso8601)
    )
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
