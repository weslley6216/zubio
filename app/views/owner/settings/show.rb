class Views::Owner::Settings::Show < Views::Base
  include Phlex::Rails::Helpers::ButtonTo

  TITLE = Components::Owner::Header::SETTINGS_LABEL
  BRAND_GROUP = "Minha marca".freeze
  SERVICE_GROUP = "Atendimento".freeze
  ACCOUNT_GROUP = "Conta".freeze
  NAME_LABEL = "Nome".freeze
  LOGO_LABEL = "Logo".freeze
  LOGO_INITIAL = "Usando a inicial".freeze
  LOGO_UPLOADED = "Logo enviada".freeze
  COLORS_LABEL = "Cores".freeze
  PANEL_LABEL = "Painel".freeze
  PANEL_FOLLOWING = "Igual à marca".freeze
  PANEL_CUSTOM = "Cor própria".freeze
  BACKGROUND_PREFIX = "Fundo".freeze
  ACCENT_PREFIX = "Destaque".freeze
  NEUTRAL_BACKGROUND = "Fundo neutro".freeze
  ADDRESS_LABEL = "Endereço do link".freeze
  SERVICES_LABEL = "Serviços".freeze
  NO_SERVICES = "Nenhum cadastrado".freeze
  WORKING_HOURS_LABEL = "Horários da semana".freeze
  SCHEDULE_EXCEPTIONS_LABEL = "Folgas e feriados".freeze
  NO_EXCEPTIONS = "Nenhuma".freeze
  UPCOMING = { one: "próxima", other: "próximas" }.freeze
  REGISTERED = { one: "cadastrado", other: "cadastrados" }.freeze
  DISABLED = { one: "desativado", other: "desativados" }.freeze

  PAGE_CLASS = "#{Components::Owner::Panel::CONTENT} grid gap-[18px] py-5".freeze
  BACK_LABEL = "Voltar".freeze
  TOP_BAR_CLASS = "flex items-center gap-3.5 border-b border-line bg-surface px-5 py-3.5".freeze
  BACK_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-full border border-line bg-surface".freeze
  TITLE_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  GROUP_CLASS = "grid max-w-2xl gap-2".freeze
  GROUP_LABEL_CLASS = "#{Components::Form::Styles::SECTION_LABEL} leading-[normal] text-ink-subtle".freeze
  LIST_CLASS = "divide-y divide-line overflow-hidden rounded-[14px] border border-line bg-surface".freeze
  ROW_CLASS = "flex min-h-11 items-center gap-3 px-4 py-3.5".freeze
  LINK_ROW_CLASS = "#{ROW_CLASS} hover:bg-surface-2".freeze
  SIGN_OUT_CLASS = "#{ROW_CLASS} w-full cursor-pointer text-left text-sm font-bold text-ink hover:bg-surface-2".freeze
  ROW_TEXT_CLASS = "grid min-w-0 flex-1 gap-0.5 leading-[normal]".freeze
  ROW_LABEL_CLASS = "text-[14px] font-bold text-ink".freeze
  ROW_SUMMARY_CLASS = "truncate text-[12px] text-ink-muted".freeze
  CHIPS_CLASS = "flex flex-none gap-1".freeze
  CHEVRON_CLASS = "h-4 w-4 flex-none text-ink-subtle".freeze

  def initialize(tenant:, branding:, service_counts:, working_hours_summary:, schedule_exceptions_count:)
    @tenant = tenant
    @branding = branding
    @service_counts = service_counts
    @working_hours_summary = working_hours_summary
    @schedule_exceptions_count = schedule_exceptions_count
  end

  def view_template
    render Views::Layouts::Application.new(title: "#{TITLE} · #{@tenant.name}", branding: @branding, panel: true) do
      render_top_bar
      main(class: PAGE_CLASS) do
        render_brand_group
        render_service_group
        render_account_group
      end
    end
  end

  private

  def render_top_bar
    header(class: TOP_BAR_CLASS, data: { top_bar: true }) do
      a(href: owner_appointments_path, class: BACK_CLASS, aria_label: BACK_LABEL) do
        render Components::Icon.new(:chevron_left, stroke_width: "2.2", class: "h-5 w-5 text-ink")
      end
      span(class: TITLE_CLASS, data: { top_title: true }) { TITLE }
    end
  end

  def render_brand_group
    render_group("brand-group", BRAND_GROUP) do
      render_link_row("name", NAME_LABEL, @tenant.name, edit_owner_brand_name_path)
      render_link_row("logo", LOGO_LABEL, logo_summary, edit_owner_brand_logo_path) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :small)
      end
      render_link_row("colors", COLORS_LABEL, colors_summary, edit_owner_brand_colors_path) { render_chips }
      render_link_row("panel", PANEL_LABEL, panel_summary, edit_owner_panel_colors_path) { render_panel_chip }
      render_row("address", ADDRESS_LABEL, @tenant.canonical_host)
    end
  end

  def render_service_group
    render_group("service-group", SERVICE_GROUP) do
      render_link_row("services", SERVICES_LABEL, services_summary, owner_services_path)
      render_link_row("working_hours", WORKING_HOURS_LABEL, @working_hours_summary, edit_owner_working_hours_path)
      render_link_row("schedule_exceptions", SCHEDULE_EXCEPTIONS_LABEL, schedule_exceptions_summary, owner_schedule_exceptions_path)
    end
  end

  def render_account_group
    render_group("account-group", ACCOUNT_GROUP) do
      li(data: { setting: "sign-out" }) do
        button_to(Components::Owner::Header::SIGN_OUT_LABEL, owner_session_path, method: :delete, class: SIGN_OUT_CLASS)
      end
    end
  end

  def render_group(id, label, &rows)
    section(aria_labelledby: id, class: GROUP_CLASS) do
      h2(id: id, class: GROUP_LABEL_CLASS) { label }
      ul(class: LIST_CLASS, &rows)
    end
  end

  def render_link_row(key, label, summary, href)
    li(data: { setting: key }) do
      a(href: href, class: LINK_ROW_CLASS) do
        render_row_text(label, summary)
        yield if block_given?
        render_chevron
      end
    end
  end

  def render_row(key, label, summary)
    li(data: { setting: key }) do
      div(class: ROW_CLASS) { render_row_text(label, summary) }
    end
  end

  def render_row_text(label, summary)
    span(class: ROW_TEXT_CLASS) do
      span(class: ROW_LABEL_CLASS) { label }
      span(class: ROW_SUMMARY_CLASS, data: { summary: true }) { summary }
    end
  end

  def render_chips
    span(class: CHIPS_CLASS) do
      render Components::ColorChip.new(attribute: :brand_background, size: :large, data: { chip: "background" }) if @branding.brand_background.present?
      render Components::ColorChip.new(attribute: :brand_600, size: :large, data: { chip: "accent" })
    end
  end

  def render_panel_chip
    return unless @branding.panel_color.present?

    span(class: CHIPS_CLASS) { render Components::ColorChip.new(attribute: :panel_color, size: :large, data: { chip: "panel" }) }
  end

  def render_chevron
    render Components::Icon.new(:chevron_right, stroke_width: "2.5", class: CHEVRON_CLASS)
  end

  def logo_summary = @tenant.branded? ? LOGO_UPLOADED : LOGO_INITIAL

  def colors_summary
    [ background_summary, "#{ACCENT_PREFIX} #{@branding.brand_600.upcase}" ].join(" · ")
  end

  def background_summary
    return NEUTRAL_BACKGROUND if @branding.brand_background.blank?

    "#{BACKGROUND_PREFIX} #{@branding.brand_background.upcase}"
  end

  def panel_summary = @branding.panel_color.present? ? PANEL_CUSTOM : PANEL_FOLLOWING

  def services_summary
    total = @service_counts.values.sum
    return NO_SERVICES if total.zero?

    inactive = @service_counts.fetch(:inactive)

    [ counted(total, REGISTERED), (counted(inactive, DISABLED) if inactive.positive?) ].compact.join(", ")
  end

  def counted(amount, words) = "#{amount} #{amount == 1 ? words.fetch(:one) : words.fetch(:other)}"

  def schedule_exceptions_summary
    return NO_EXCEPTIONS if @schedule_exceptions_count.zero?

    counted(@schedule_exceptions_count, UPCOMING)
  end
end
