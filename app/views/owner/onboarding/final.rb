class Views::Owner::Onboarding::Final < Views::Base
  TITLE = "Sua página está no ar".freeze
  SUBTITLE = "Confira como ficou e mande o link aos clientes.".freeze
  CONFIGURED_LABEL = "O que você configurou".freeze
  EDIT_LABEL = "Editar".freeze
  BRAND_SUBTITLE = "Nome, logo e cores".freeze
  LOGO_NOTICE = "Sem logo ainda? Você pode subir depois, em Configurações.".freeze
  DASHBOARD_LABEL = "Ir para o meu painel".freeze
  NO_SERVICES = "Nenhum serviço cadastrado ainda.".freeze
  ADD_SERVICE_LABEL = "Cadastrar o primeiro serviço".freeze
  NO_DAYS = "Nenhum dia definido ainda.".freeze

  MAIN_CLASS = "flex min-h-dvh w-full flex-col bg-canvas".freeze
  BANNER_CLASS = "bg-(--theme-accent) pt-8 pb-10.5 text-(--theme-on-accent) lg:pt-12 lg:pb-23".freeze
  BANNER_COLUMN_CLASS = "mx-auto flex w-full max-w-md flex-col px-6 lg:max-w-none lg:flex-row lg:items-center lg:gap-6 lg:px-10 xl:px-50".freeze
  BADGE_CLASS = "mb-3.5 grid h-13 w-13 flex-none place-items-center rounded-full bg-white/33 lg:mb-0 lg:h-16 lg:w-16".freeze
  BADGE_ICON_CLASS = "h-7 w-7 lg:h-8.5 lg:w-8.5".freeze
  HEADING_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-[-0.025em] text-balance lg:text-[36px]".freeze
  SUBTITLE_CLASS = "mt-2 text-sm leading-[normal] font-medium lg:mt-1.5 lg:text-[16px]".freeze

  BODY_CLASS = "-mt-5 lg:mt-0 mx-auto flex w-full max-w-md flex-grow flex-col gap-3.5 px-6 lg:max-w-none lg:grid lg:grid-cols-[540px_minmax(0,1fr)] lg:items-start lg:gap-7 lg:px-10 xl:px-50".freeze
  LINK_COLUMN_CLASS = "lg:-mt-14".freeze
  SUMMARY_COLUMN_CLASS = "flex flex-col gap-3.5 lg:gap-3 lg:pt-7".freeze
  CONFIGURED_LABEL_CLASS = "text-[11px] leading-[normal] font-bold uppercase tracking-[0.08em] text-ink-subtle".freeze
  ROWS_CLASS = "grid gap-3.5 lg:gap-3".freeze
  ROW_CLASS = "flex min-h-14 items-center gap-3 rounded-xl border border-line bg-surface px-3.5 py-3".freeze
  ROW_TEXT_CLASS = "min-w-0 flex-grow".freeze
  ROW_COLUMN_CLASS = "flex min-w-0 flex-grow flex-col gap-0.5".freeze
  ROW_PRIMARY_CLASS = "block truncate text-sm leading-[normal] font-bold text-ink".freeze
  ROW_SUBTITLE_CLASS = "block truncate text-xs leading-[normal] font-normal text-ink-muted".freeze
  ROW_EDIT_CLASS = "relative text-[13px] leading-[normal] font-extrabold text-(--theme-accent-ink) after:absolute after:-inset-3.5".freeze
  LOGO_NOTICE_CLASS = "flex items-center gap-3 rounded-xl border border-dashed border-line-strong bg-surface px-4 py-2.5 text-[13px] leading-normal text-ink-muted".freeze
  LOGO_NOTICE_ICON_CLASS = "h-5 w-5 flex-none text-ink-muted".freeze
  FOOTER_CLASS = "mx-auto flex w-full max-w-md flex-col gap-2 px-6 pt-4 pb-6 lg:max-w-none lg:flex-row lg:items-center lg:justify-end lg:gap-4 lg:border-t lg:border-line lg:bg-surface lg:px-10 lg:py-4.25".freeze
  DASHBOARD_LINK_CLASS = "grid min-h-[50px] place-items-center rounded-xl border-[1.5px] border-line-strong text-base leading-[normal] font-extrabold text-ink lg:min-w-[220px] lg:px-6".freeze
  ADD_SERVICE_CLASS = "flex min-h-11 items-center text-[13px] font-bold text-(--theme-accent-ink)".freeze

  def initialize(tenant:, branding:, owner_name:, services:, working_hours:, logo_attached:)
    @tenant = tenant
    @branding = branding
    @owner_name = owner_name
    @services = services
    @working_hours = working_hours
    @logo_attached = logo_attached
  end

  def view_template
    render Views::Layouts::Application.new(title: TITLE, branding: @branding, view_transition: true, owner_app: true) do
      main(class: MAIN_CLASS, data: { onboarding_ink: true }) do
        render Components::Owner::Onboarding::TopBar.new(logout: false)
        render_banner
        render_body
        render_footer
      end
    end
  end

  private

  def render_banner
    div(class: BANNER_CLASS) do
      div(class: BANNER_COLUMN_CLASS) do
        div(class: BADGE_CLASS, data: { final_badge: true }) { render_check_icon }
        div do
          h1(class: HEADING_CLASS) { "#{TITLE}, #{first_name}" }
          p(class: SUBTITLE_CLASS) { SUBTITLE }
        end
      end
    end
  end

  def render_check_icon
    render Components::Icon.new(:check, stroke_width: "2.6", class: BADGE_ICON_CLASS)
  end

  def render_body
    div(class: BODY_CLASS) do
      div(class: LINK_COLUMN_CLASS) { render Components::Owner::ShareLink.new(host: @tenant.canonical_host, name: @tenant.name, desktop_label: Components::Owner::ShareLink::LABEL) }
      div(class: SUMMARY_COLUMN_CLASS) do
        span(class: CONFIGURED_LABEL_CLASS, data: { configured_label: true }) { CONFIGURED_LABEL }
        div(class: ROWS_CLASS) do
          render_brand_row
          render_services_row
          render_schedule_row
        end
        render_logo_notice unless @logo_attached
      end
    end
  end

  def render_brand_row
    div(class: ROW_CLASS, data: { summary_row: true }) do
      render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :row)
      div(class: ROW_COLUMN_CLASS) do
        span(class: ROW_PRIMARY_CLASS) { @tenant.name }
        span(class: ROW_SUBTITLE_CLASS) { BRAND_SUBTITLE }
      end
      a(href: edit_owner_brand_name_path, class: ROW_EDIT_CLASS) { EDIT_LABEL }
    end
  end

  def render_services_row
    div(class: ROW_CLASS, data: { summary_row: true }) do
      if @services.empty?
        div(class: ROW_TEXT_CLASS) { span(class: ROW_PRIMARY_CLASS) { NO_SERVICES } }
      else
        div(class: ROW_COLUMN_CLASS) do
          span(class: ROW_PRIMARY_CLASS) { pluralized_services }
          span(class: ROW_SUBTITLE_CLASS, data: { summary_value: true }) { services_durations }
        end
        a(href: owner_services_path, class: ROW_EDIT_CLASS) { EDIT_LABEL }
      end
    end
  end

  def render_schedule_row
    div(class: ROW_CLASS, data: { summary_row: true }) do
      if @working_hours.blank?
        div(class: ROW_TEXT_CLASS) { span(class: ROW_PRIMARY_CLASS) { NO_DAYS } }
      else
        summary = WorkingHour::Summary.new(@working_hours)
        div(class: ROW_COLUMN_CLASS) do
          span(class: ROW_PRIMARY_CLASS) { summary.weekdays_label }
          span(class: ROW_SUBTITLE_CLASS, data: { summary_value: true }) { summary.day_bands }
        end
        a(href: edit_owner_working_hours_path, class: ROW_EDIT_CLASS) { EDIT_LABEL }
      end
    end
  end

  def render_logo_notice
    div(class: LOGO_NOTICE_CLASS, data: { logo_notice: true }) do
      render_logo_icon
      plain LOGO_NOTICE
    end
  end

  def render_logo_icon
    render Components::Icon.new(:arrow_down_to_line, class: LOGO_NOTICE_ICON_CLASS)
  end

  def render_footer
    div(class: FOOTER_CLASS) do
      a(href: owner_panel_path, class: DASHBOARD_LINK_CLASS) { DASHBOARD_LABEL }
      a(href: new_owner_service_path, class: ADD_SERVICE_CLASS) { ADD_SERVICE_LABEL } if @services.empty?
    end
  end

  def first_name = @owner_name.to_s.split.first

  def pluralized_services = "#{@services.size} #{@services.size == 1 ? 'serviço' : 'serviços'}"

  def services_durations = ::Service::Duration.band(@services.map(&:duration_minutes))
end
