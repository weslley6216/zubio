class Views::Client::Establishments::Show < Views::Base
  EMPTY_TITLE = "Nenhum serviço publicado ainda".freeze
  EMPTY_BODY = "Este estabelecimento ainda não publicou serviços para agendamento.".freeze
  SHARE_DESCRIPTION = "Agende seu horário online — %s.".freeze
  TITLE = "Escolha o serviço".freeze
  DESKTOP_TITLE = "Serviços".freeze
  SUBTITLE = "Depois você escolhe o dia e o horário.".freeze

  MY_APPOINTMENTS_LABEL = "Meus horários".freeze
  MY_APPOINTMENTS_DESKTOP_LABEL = "Meus agendamentos".freeze

  PAGE_CLASS = "flex min-h-dvh flex-col bg-(--theme-bg) text-(--theme-on-bg)".freeze
  BAR_CLASS = "px-5 pt-6 pb-2 lg:px-16 lg:pt-6.5 lg:pb-4.5".freeze
  IDENTITY_ROW_CLASS = "mx-auto flex w-full max-w-2xl items-center gap-3 lg:max-w-none lg:gap-4".freeze
  IDENTITY_TEXT_CLASS = "flex min-w-0 flex-grow flex-col gap-0.5 leading-[normal]".freeze
  NAME_CLASS = "text-[20px] font-extrabold tracking-[-0.02em] lg:text-[24px] lg:tracking-normal".freeze
  HOURS_CLASS = "text-[13px] text-(--theme-on-bg-muted) whitespace-nowrap truncate lg:text-[14px]".freeze
  MY_APPOINTMENTS_CLASS = "flex flex-none flex-col items-center gap-1 leading-[normal] lg:min-h-11 lg:flex-row lg:gap-2 lg:rounded-xl lg:bg-(--theme-bg-tint) lg:px-4".freeze
  MY_APPOINTMENTS_ICON_WRAP_CLASS = "relative grid h-11 w-11 place-items-center rounded-xl bg-(--theme-bg-tint) lg:contents".freeze
  MY_APPOINTMENTS_ICON_CLASS = "h-5 w-5 lg:hidden".freeze
  MY_APPOINTMENTS_BADGE_CLASS = "absolute top-[-3px] right-[-3px] min-w-[18px] h-[18px] rounded-full bg-(--theme-accent) px-[5px] text-center text-[11px] leading-[18px] font-extrabold text-(--theme-on-accent) tabular-nums lg:static lg:order-last".freeze
  MY_APPOINTMENTS_CAPTION_CLASS = "text-[11px] font-bold lg:text-[14px]".freeze
  LIST_CLASS = "grid grid-cols-2 gap-3 lg:grid-cols-3 lg:gap-3.5".freeze
  SHEET_CLASS = "mx-auto grid w-full max-w-2xl gap-3.5 px-5 pb-5".freeze
  CATALOG_SHEET_CLASS = "pt-3.5 lg:mx-0 lg:max-w-none lg:content-start lg:gap-3.5 lg:px-0 lg:pt-0".freeze
  EMPTY_SHEET_CLASS = "pt-5".freeze
  CATALOG_GRID_CLASS = "lg:grid lg:flex-1 lg:grid-cols-[minmax(0,1fr)_460px] lg:gap-8 lg:px-16 lg:pt-3 lg:pb-9 lg:items-stretch".freeze
  BOOKING_COLUMN_CLASS = "hidden lg:flex lg:flex-col".freeze
  TITLE_BLOCK_CLASS = "grid gap-[3px] pt-2.5 lg:pt-0".freeze
  TITLE_CLASS = "text-xl leading-[normal] font-extrabold tracking-[-0.02em] lg:hidden".freeze
  DESKTOP_TITLE_CLASS = "hidden leading-[normal] lg:block #{Components::Client::Bookings::Panel::EMBEDDED_TITLE_CLASS}".freeze
  SUBTITLE_CLASS = "text-[13px] leading-[normal] text-(--theme-on-bg-muted) lg:hidden".freeze
  EMPTY_CLASS = "grid gap-2 rounded-2xl bg-(--theme-card) p-6 text-(--theme-on-card)".freeze
  EMPTY_TITLE_CLASS = "text-lg leading-[normal] font-extrabold".freeze
  EMPTY_BODY_CLASS = "text-sm leading-[1.5] text-(--theme-on-card-muted)".freeze
  PRICE_CLASS = "text-[14px] leading-[normal] font-extrabold lg:text-[17px]".freeze
  UNPRICED_CLASS = "text-xs leading-[normal] font-bold text-(--theme-on-card-muted)".freeze
  NOTICE_CLASS = "flex items-start gap-2.5 rounded-2xl bg-(--theme-card) px-3.5 py-3 text-(--theme-on-card) ring-[1.5px] ring-(--theme-danger-on-card) ring-inset".freeze
  NOTICE_ICON_CLASS = "h-[18px] w-[18px] flex-none text-(--theme-danger-on-card)".freeze
  NOTICE_TEXT_CLASS = "text-[13px] leading-[1.5]".freeze

  def initialize(tenant:, branding:, services:, hours: nil, authenticated: false, my_appointments_count: nil, app_installed: false)
    @tenant = tenant
    @branding = branding
    @services = services
    @hours = hours
    @authenticated = authenticated
    @my_appointments_count = my_appointments_count
    @app_installed = app_installed
  end

  def view_template
    render Views::Layouts::Application.new(title: @tenant.name, branding: @branding, social: social_meta, flash_in_content: true, theme_bg: true) do
      div(class: PAGE_CLASS, data: { page: true }) do
        render_brand_bar
        @services.empty? ? render_empty_main : render_catalog_grid
      end
    end
  end

  private

  def render_brand_bar
    header(class: BAR_CLASS) do
      div(class: IDENTITY_ROW_CLASS) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :showcase, tone: :card)
        div(class: IDENTITY_TEXT_CLASS) do
          h1(class: NAME_CLASS) { @tenant.name }
          span(class: HOURS_CLASS, data: { opening_hours: true }) { @hours } if @hours
        end
        render_my_appointments_button
      end
    end
  end

  def render_my_appointments_button
    a(href: my_appointments_href, aria_label: button_aria, data: { my_appointments_button: true }, class: MY_APPOINTMENTS_CLASS) do
      div(class: MY_APPOINTMENTS_ICON_WRAP_CLASS) do
        render_my_appointments_icon
        span(class: MY_APPOINTMENTS_BADGE_CLASS, data: { my_appointments_badge: true }) { @my_appointments_count.to_s } if badge?
      end
      span(class: MY_APPOINTMENTS_CAPTION_CLASS) do
        span(class: "lg:hidden") { MY_APPOINTMENTS_LABEL }
        span(class: "hidden lg:inline") { MY_APPOINTMENTS_DESKTOP_LABEL }
      end
    end
  end

  def render_my_appointments_icon
    render Components::Icon.new(:calendar, class: MY_APPOINTMENTS_ICON_CLASS)
  end

  def badge? = @my_appointments_count.to_i.positive?

  def my_appointments_href = @authenticated ? client_my_appointments_path : new_client_session_path

  def button_aria
    return MY_APPOINTMENTS_DESKTOP_LABEL unless badge?

    "#{MY_APPOINTMENTS_DESKTOP_LABEL}, #{@my_appointments_count} #{@my_appointments_count == 1 ? "próximo" : "próximos"}"
  end

  def social_meta
    Components::SocialMeta.new(
      title: @tenant.name,
      description: SHARE_DESCRIPTION % @tenant.name,
      url: root_url(host: @tenant.canonical_host),
      image_url: share_image_url
    )
  end

  def share_image_url
    variant = @branding.social_image_variant
    rails_storage_proxy_url(variant, host: @tenant.canonical_host) if variant
  end

  def render_empty_main
    render_main(EMPTY_SHEET_CLASS) { render_empty_state }
  end

  def render_catalog_grid
    div(class: CATALOG_GRID_CLASS, data: { controller: "booking-desktop" }) do
      render_main(CATALOG_SHEET_CLASS) { render_catalog }
      div(class: BOOKING_COLUMN_CLASS) { render Components::Client::Bookings::PanelFrame.new }
    end
  end

  def render_main(sheet_class)
    main(class: [ SHEET_CLASS, sheet_class ]) do
      yield
      render_install_invite unless @authenticated && @app_installed
    end
  end

  def render_catalog
    render_signin_failed_notice if flash[:alert]
    div(class: TITLE_BLOCK_CLASS) do
      h1(class: TITLE_CLASS) { TITLE }
      h1(class: DESKTOP_TITLE_CLASS) { DESKTOP_TITLE }
      p(class: SUBTITLE_CLASS) { SUBTITLE }
    end
    ul(class: LIST_CLASS, data: { catalog: true, action: "click->booking-desktop#select" }) do
      @services.each do |service|
        render Components::Service::Card.new(service: service, href: service_href(service), variant: :tile, description: service.description) do
          render_price(service)
        end
      end
    end
  end

  def render_signin_failed_notice
    div(class: NOTICE_CLASS) do
      render Components::Icon.new(:circle_alert, class: NOTICE_ICON_CLASS)
      span(class: NOTICE_TEXT_CLASS) { flash[:alert] }
    end
  end

  def service_href(service) = new_client_service_booking_path(service)

  def render_price(service)
    cents = service.public_price_cents
    span(class: cents ? PRICE_CLASS : UNPRICED_CLASS) { ::Service::Price.compact_label(cents) }
  end

  def render_empty_state
    div(class: EMPTY_CLASS) do
      h2(class: EMPTY_TITLE_CLASS) { EMPTY_TITLE }
      p(class: EMPTY_BODY_CLASS) { EMPTY_BODY }
    end
  end

  def render_install_invite
    render Components::InstallInvite.for_client(
      name: @tenant.name, icon: @branding.invite_icon, initial: @tenant.initial,
      require_visit: !@authenticated,
      standalone_path: (client_app_installation_path if @authenticated)
    )
  end
end
