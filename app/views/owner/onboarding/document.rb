class Views::Owner::Onboarding::Document < Views::Base
  include Components::Form::Styles

  TITLE = "Zubio".freeze

  WELCOME_TITLE = "Vamos montar a sua página de agendamentos".freeze
  WELCOME_SUBTITLE = "Cinco perguntas rápidas. No fim você sai com um link para mandar para os seus clientes.".freeze
  WELCOME_GROUPS = [ "Sua marca: nome, logo e cor", "O que você cobra", "Quando você atende" ].freeze
  START_LABEL = "Começar".freeze
  WELCOME_NOTE = "Leva menos de três minutos. Dá para mudar tudo depois.".freeze

  BRAND_GROUP = "Sua marca".freeze
  CHARGE_GROUP = "O que você cobra".freeze
  ATTEND_GROUP = "Quando você atende".freeze

  CONTINUE_LABEL = "Continuar".freeze
  SKIP_LABEL = "Pular por enquanto".freeze
  SKIP_CLASS = "group-has-[[data-logo-target=preview]:not([hidden])]/screen:hidden".freeze
  SUBMIT_LABEL = "Publicar minha página".freeze
  SUBMIT_LOCK_LABEL = "Criando sua página…".freeze

  SERVICES_TITLE = "Cadastre o que você faz".freeze
  SERVICES_SUBTITLE = "Digite a duração exata de cada serviço.".freeze
  NEW_SERVICE_LABEL = "Novo serviço".freeze
  ADD_SERVICE_LABEL = "Adicionar à lista".freeze
  EDITING_LABEL = "Editando".freeze
  SAVE_SERVICE_LABEL = "Salvar alterações".freeze
  SERVICES_HELP = "Sem preço fixo? Deixe em branco: o cliente vê “sob consulta”.".freeze
  EDIT_LABEL = "Editar".freeze
  REMOVE_LABEL = "Remover".freeze

  HOURS_TITLE = "Em quais dias você atende?".freeze
  HOURS_SUBTITLE = "Depois você ajusta cada dia separadamente.".freeze

  MAIN_CLASS = "mx-auto flex min-h-dvh w-full max-w-md flex-col bg-canvas lg:max-w-none".freeze
  CONTROLLER_CLASS = "flex min-h-0 flex-grow flex-col".freeze

  WELCOME_SECTION_CLASS = "flex min-h-0 flex-grow flex-col".freeze
  WELCOME_TOP_CLASS = "hidden lg:flex lg:h-18 lg:flex-none lg:items-center lg:justify-between lg:border-b lg:border-line lg:bg-surface lg:px-10".freeze
  WELCOME_BRAND_CLASS = "lg:flex lg:items-center lg:gap-2.5".freeze
  WELCOME_BRAND_LABEL_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-tight text-ink".freeze
  WELCOME_LOGOUT_LABEL = "Salvar e continuar depois".freeze
  WELCOME_LOGOUT_CLASS = "text-[14px] leading-[normal] font-bold text-ink-muted".freeze
  WELCOME_CLASS = "flex flex-grow flex-col justify-between px-6 pt-8 pb-6 lg:flex-none lg:items-center lg:justify-center lg:gap-10 lg:px-0 lg:py-0".freeze
  WELCOME_STACK_CLASS = "flex flex-col gap-3.5 lg:w-[560px] lg:gap-4.5".freeze
  WELCOME_HEADING_CLASS = "text-[26px] leading-[1.15] font-extrabold tracking-tight text-balance text-ink lg:text-[40px] lg:leading-[1.12] lg:tracking-[-0.03em]".freeze
  WELCOME_SUBTITLE_CLASS = "text-[15px] leading-[1.55] text-ink-muted lg:text-[17px]".freeze
  WELCOME_GROUPS_CLASS = "mt-0.5 flex flex-col gap-2 lg:mt-1.5 lg:grid lg:grid-cols-3 lg:gap-2.5".freeze
  WELCOME_GROUP_ROW_CLASS = "flex items-center gap-2.5 text-sm text-ink-muted lg:flex-col lg:items-start lg:gap-2.5 lg:rounded-[14px] lg:border lg:border-line lg:bg-surface lg:p-4 lg:font-bold lg:leading-[1.35] lg:text-ink".freeze
  WELCOME_MARKER_CLASS = "grid h-5.5 w-5.5 flex-none place-items-center rounded-full bg-[#E6E1FD] text-[11px] font-extrabold text-[#4830C4] lg:h-6.5 lg:w-6.5 lg:text-[12px]".freeze
  WELCOME_FOOTER_CLASS = "flex flex-col gap-3 lg:w-[560px] lg:flex-row lg:items-center lg:gap-4".freeze
  WELCOME_BUTTON_CLASS = "min-h-13 w-full rounded-xl bg-zubio text-base font-extrabold text-on-zubio lg:w-auto lg:min-w-[220px] lg:px-7".freeze
  WELCOME_NOTE_CLASS = "text-center text-xs text-ink-subtle lg:text-left lg:text-[13px]".freeze

  QUESTION_TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink lg:text-[36px]".freeze
  QUESTION_SUBTITLE_CLASS = "-mt-1.5 text-[14px] leading-[1.5] text-ink-muted lg:text-[16px]".freeze
  SERVICES_LIST_CLASS = "flex flex-col gap-3.5".freeze
  SERVICE_ROW_CLASS = "flex items-center gap-3 rounded-xl border border-line bg-surface px-3.5 py-3".freeze
  SERVICE_TEXT_CLASS = "min-w-0 flex-grow".freeze
  SERVICE_NAME_CLASS = "block truncate text-[14px] leading-[normal] font-bold text-ink".freeze
  SERVICE_META_CLASS = "mt-0.5 block text-[12px] leading-[normal] text-ink-muted".freeze
  SERVICE_ACTION_CLASS = "grid h-10 w-10 flex-none place-items-center rounded-[9px] border border-line bg-surface".freeze
  SERVICE_ICON_CLASS = "h-4 w-4".freeze
  NEW_SERVICE_CARD_CLASS = "grid gap-3 rounded-2xl border-2 border-(--theme-accent) bg-surface p-4 shadow-[0_2px_8px_rgba(44,108,176,0.12)] lg:grid-cols-[auto_1fr] lg:items-end lg:gap-x-2.5".freeze
  NEW_SERVICE_LABEL_CLASS = "#{SECTION_LABEL} leading-[normal] text-ink-subtle lg:order-1 lg:col-span-2".freeze
  ADD_SERVICE_BUTTON_CLASS = "flex min-h-11.5 items-center justify-center gap-2 rounded-xl border-[1.5px] border-(--theme-accent) bg-(--theme-accent-soft) text-[15px] leading-[normal] font-extrabold text-(--theme-accent-soft-ink) lg:order-3".freeze
  SERVICES_HELP_CLASS = "text-[12px] leading-[1.45] text-ink-muted lg:order-5 lg:col-span-2".freeze

  def initialize(tenant:, branding:, services:, schedule:, open_section:, page_stylesheet:, direct_upload_url:)
    @tenant = tenant
    @branding = branding
    @services = services
    @schedule = schedule
    @open_section = open_section
    @page_stylesheet = page_stylesheet
    @direct_upload_url = direct_upload_url
  end

  def view_template
    render Views::Layouts::Application.new(title: TITLE, branding: @branding, page_stylesheet: @page_stylesheet, view_transition: true, owner_app: true) do
      main(class: MAIN_CLASS) do
        div(class: CONTROLLER_CLASS, data: root_data) do
          form_with(url: owner_onboarding_path, method: :post, class: CONTROLLER_CLASS, data: {
            turbo: false, controller: "submit-lock field-errors", submit_lock_label_value: SUBMIT_LOCK_LABEL,
            action: "input->onboarding#save change->onboarding#save logo:settled->onboarding#save logo:restored->onboarding#syncLogo color-swatch:connected->onboarding#syncLogo submit->onboarding#submit #{SUBMIT_LOCK_ACTIONS}"
          }) do
            render_welcome
            render Components::Owner::Onboarding::Screen.new(section: "name", group: BRAND_GROUP, position: 1, primary: CONTINUE_LABEL, platform_primary: true, platform_bar: true, hidden: @open_section != "name", preview: Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding)) do
              render Components::Owner::BrandQuestion::Name.new(tenant: @tenant, branding: @branding, deriving: true)
            end
            render Components::Owner::Onboarding::Screen.new(section: "logo", group: BRAND_GROUP, position: 2, primary: CONTINUE_LABEL, platform_primary: true, platform_bar: true, secondary: SKIP_LABEL, secondary_class: SKIP_CLASS, gutter: :journey, hidden: @open_section != "logo", preview: Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding)) do
              render Components::Owner::BrandQuestion::Logo.new(tenant: @tenant, branding: @branding, direct_upload_url: @direct_upload_url, onboarding: true)
            end
            render Components::Owner::Onboarding::Screen.new(section: "colors", group: BRAND_GROUP, position: 3, primary: CONTINUE_LABEL, platform_primary: true, gutter: :journey, hidden: @open_section != "colors") do
              render Components::Owner::BrandQuestion::Colors.new(tenant: @tenant, branding: @branding, suggest_combos: true)
            end
            render Components::Owner::Onboarding::Screen.new(section: "services", group: CHARGE_GROUP, position: 4, primary: CONTINUE_LABEL, count: true, gutter: :journey, hidden: @open_section != "services", preview: Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding)) do
              render_services
            end
            render Components::Owner::Onboarding::Screen.new(section: "working_hours", group: ATTEND_GROUP, position: 5, primary: SUBMIT_LABEL, submit: true, gutter: :journey, hidden: @open_section != "working_hours", preview: Components::Owner::Onboarding::Preview.new(tenant: @tenant, branding: @branding)) do
              render_working_hours
            end
          end
        end
      end
    end
  end

  private

  def root_data
    {
      controller: "onboarding brand-address",
      brand_address_suffix_value: Tenant::PLATFORM_HOST,
      brand_address_max_length_value: Tenant::SUBDOMAIN_LENGTH.max,
      onboarding_tenant_value: @tenant.id,
      onboarding_open_value: @open_section,
      onboarding_new_service_label_value: NEW_SERVICE_LABEL,
      onboarding_editing_label_value: EDITING_LABEL,
      onboarding_add_service_label_value: ADD_SERVICE_LABEL,
      onboarding_save_service_label_value: SAVE_SERVICE_LABEL,
      onboarding_duration_min_value: ::Service::MIN_DURATION_MINUTES,
      onboarding_duration_max_value: ::Service::MAX_DURATION_MINUTES,
      onboarding_duration_step_value: ::Service::DURATION_STEP_MINUTES,
      onboarding_duration_message_value: ::Service::DURATION_GUIDANCE_MESSAGE,
      onboarding_brand_name_message_value: Tenant::NAME_REQUIRED_MESSAGE,
      preview_bg: @branding.background_hex.presence || "none",
      preview_accent: @branding.accent_hex
    }
  end

  def render_welcome
    section(class: WELCOME_SECTION_CLASS, hidden: @open_section != "welcome", data: { onboarding_target: "section", onboarding_section: "welcome" }) do
      render_welcome_top
      div(class: WELCOME_CLASS) do
        div(class: WELCOME_STACK_CLASS) do
          render Components::Platform::Emblem.new(size: :onboarding)
          h1(class: WELCOME_HEADING_CLASS) { WELCOME_TITLE }
          p(class: WELCOME_SUBTITLE_CLASS) { WELCOME_SUBTITLE }
          div(class: WELCOME_GROUPS_CLASS) { WELCOME_GROUPS.each_with_index { |text, index| render_welcome_group(text, index) } }
        end
        div(class: WELCOME_FOOTER_CLASS) do
          button(type: "button", class: WELCOME_BUTTON_CLASS, data: { action: "onboarding#next" }) { START_LABEL }
          p(class: WELCOME_NOTE_CLASS) { WELCOME_NOTE }
        end
      end
    end
  end

  def render_welcome_top
    div(class: WELCOME_TOP_CLASS) do
      div(class: WELCOME_BRAND_CLASS) do
        render Components::Platform::Emblem.new(size: :header)
        span(class: WELCOME_BRAND_LABEL_CLASS) { "Zubio" }
      end
      a(href: owner_session_path, class: WELCOME_LOGOUT_CLASS, data: { turbo: true, turbo_method: :delete }) { WELCOME_LOGOUT_LABEL }
    end
  end

  def render_welcome_group(text, index)
    div(class: WELCOME_GROUP_ROW_CLASS) do
      span(class: WELCOME_MARKER_CLASS) { (index + 1).to_s }
      plain text
    end
  end

  def render_services
    h1(class: QUESTION_TITLE_CLASS) { SERVICES_TITLE }
    p(class: QUESTION_SUBTITLE_CLASS) { SERVICES_SUBTITLE }
    div(class: SERVICES_LIST_CLASS, data: services_list_data) { @services.each { |service| render_service_row(service) } }
    template(data: { onboarding_target: "serviceRowTemplate" }) { render_service_row(::Service.new) }
    render_new_service_card
  end

  def services_list_data
    data = { onboarding_target: "servicesList" }
    data[:onboarding_services_prefilled] = true if @services.any?
    data
  end

  def render_service_row(service)
    div(class: SERVICE_ROW_CLASS, data: { service_row: true }) do
      div(class: SERVICE_TEXT_CLASS) do
        span(class: SERVICE_NAME_CLASS, data: { service_name: true }) { service.name }
        span(class: SERVICE_META_CLASS, data: { service_meta: true }) { service_meta(service) }
        div(data: { service_errors: true }) { render Components::Form::Errors.new(messages: service.errors.full_messages) }
      end
      render_service_action(EDIT_LABEL, "onboarding#editService") { render_edit_icon }
      render_service_action(REMOVE_LABEL, "onboarding#removeService") { render_remove_icon }
      input(type: "hidden", name: "services[][name]", value: service.name, data: { service_field: "name" })
      input(type: "hidden", name: "services[][duration_minutes]", value: service.duration_minutes, data: { service_field: "duration_minutes" })
      input(type: "hidden", name: "services[][price]", value: service.price, data: { service_field: "price" })
    end
  end

  def service_meta(service)
    return "" if service.duration_minutes.blank?

    "#{::Service::Duration.label(service.duration_minutes)} · #{::Service::Price.label(service.price_cents)}"
  end

  def render_service_action(label, action)
    button(type: "button", class: SERVICE_ACTION_CLASS, aria_label: label, data: { action: action }) { yield }
  end

  def render_edit_icon
    render Components::Icon.new(:pen_line, class: "#{SERVICE_ICON_CLASS} text-ink")
  end

  def render_remove_icon
    render Components::Icon.new(:trash, class: "#{SERVICE_ICON_CLASS} text-danger")
  end

  def render_new_service_card
    div(class: NEW_SERVICE_CARD_CLASS) do
      span(class: NEW_SERVICE_LABEL_CLASS, data: { onboarding_target: "cardLabel" }) { NEW_SERVICE_LABEL }
      render Components::Owner::Service::Fields.new(service: ::Service.new, onboarding: true)
      button(type: "button", class: ADD_SERVICE_BUTTON_CLASS, data: { action: "onboarding#addService" }) do
        render_add_service_icon
        span(data: { onboarding_target: "commitLabel" }) { ADD_SERVICE_LABEL }
      end
      p(class: SERVICES_HELP_CLASS) { SERVICES_HELP }
    end
  end

  def render_add_service_icon
    render Components::Icon.new(:plus, stroke_width: "2.4", class: "h-4.5 w-4.5")
  end

  def render_working_hours
    h1(class: QUESTION_TITLE_CLASS) { HOURS_TITLE }
    p(class: QUESTION_SUBTITLE_CLASS) { HOURS_SUBTITLE }
    render Components::Owner::WorkingHours::Fields.new(schedule: @schedule)
  end
end
