class Views::Owner::Services::Index < Views::Base
  include Phlex::Rails::Helpers::ButtonTo

  TITLE = "O que eu faço".freeze
  SUBTITLE = "Ativos aparecem na sua página. Desativados ficam guardados com o histórico.".freeze
  ACTIVE_LABEL = "Ativo".freeze
  DISABLED_LABEL = "Desativado".freeze
  HIDDEN_PRICE_LABEL = "Preço oculto".freeze
  EMPTY_TITLE = "Nenhum serviço cadastrado".freeze
  EMPTY_BODY = "Cadastre o primeiro serviço que você oferece para montar seu catálogo.".freeze
  NEW_LABEL = "Novo".freeze
  NEW_SUFFIX = " serviço".freeze
  NEW_ACCESSIBLE_LABEL = "Novo serviço".freeze
  FIRST_LABEL = "Cadastrar primeiro serviço".freeze
  COLUMN_SERVICE = "Serviço".freeze
  COLUMN_DURATION = "Duração".freeze
  COLUMN_PRICE = "Preço".freeze
  COLUMN_SITUATION = "Situação".freeze

  PAGE_CLASS = "#{Components::Owner::Panel::CONTENT} grid gap-3.5 pt-5 pb-10 lg:gap-6 lg:py-8".freeze
  HEADING_BLOCK_CLASS = "grid grid-cols-[1fr_auto] items-center gap-x-3 gap-y-1 leading-[normal] lg:items-end lg:gap-x-4".freeze
  HEADING_CLASS = "text-[22px] font-extrabold tracking-[-0.02em] text-ink lg:text-[28px]".freeze
  SUBTITLE_CLASS = "hidden text-[14px] text-ink-muted lg:col-start-1 lg:block".freeze
  ACTION_CLASS = "inline-flex min-h-11 flex-none items-center justify-self-start gap-1.5 rounded-[10px] bg-(--theme-accent-vivid) px-3.5 text-sm leading-[normal] font-bold text-(--theme-on-accent-vivid) hover:opacity-90 lg:gap-2 lg:px-[18px] lg:row-span-2 lg:self-end".freeze
  PLUS_ICON_CLASS = "h-[18px] w-[18px] flex-none".freeze
  LIST_CLASS = "grid max-w-2xl gap-2.5 lg:hidden".freeze
  PRICE_CLASS = "flex-none rounded-full bg-(--theme-accent-soft) px-3 py-[7px] text-[13px] leading-[normal] font-extrabold tabular-nums text-(--theme-accent-soft-ink)".freeze
  DISABLED_PRICE_CLASS = "flex-none rounded-full bg-surface-3 px-3 py-[7px] text-[13px] leading-[normal] font-extrabold tabular-nums text-ink-subtle".freeze
  CARD_SIDE_CLASS = "flex flex-none flex-col items-end gap-2 min-[360px]:flex-row min-[360px]:items-center min-[360px]:gap-3".freeze
  EMPTY_CLASS = "grid max-w-2xl gap-2 rounded-xl border border-line bg-surface p-6".freeze
  EMPTY_TITLE_CLASS = "text-lg font-bold text-ink".freeze
  EMPTY_BODY_CLASS = "text-sm text-ink-muted".freeze
  TABLE_CLASS = "hidden overflow-hidden rounded-2xl border border-line bg-surface leading-[normal] lg:block".freeze
  TABLE_GRID = "grid grid-cols-[minmax(0,1fr)_120px_140px_130px_96px] gap-4 px-5".freeze
  TABLE_HEADER_CLASS = "#{TABLE_GRID} border-b border-line py-3".freeze
  TABLE_ROW_CLASS = "#{TABLE_GRID} items-center border-b border-line py-4".freeze
  TABLE_ROW_DISABLED_CLASS = "#{TABLE_ROW_CLASS} bg-surface-2".freeze
  TABLE_HEADER_LABEL_CLASS = "text-[11px] font-bold uppercase tracking-[0.08em] text-ink-muted".freeze
  TABLE_NAME_CELL_CLASS = "flex min-w-0 flex-col gap-[3px]".freeze
  TABLE_NAME_CLASS = "text-[15px] font-bold text-ink".freeze
  TABLE_NAME_DISABLED_CLASS = "text-[15px] font-bold text-ink-muted".freeze
  TABLE_DESCRIPTION_CLASS = "text-[13px] text-ink-muted".freeze
  TABLE_DURATION_CLASS = "flex items-center gap-1.5 text-[14px] font-semibold tabular-nums text-ink-muted".freeze
  TABLE_DURATION_DISABLED_CLASS = "flex items-center gap-1.5 text-[14px] font-semibold tabular-nums text-ink-subtle".freeze
  TABLE_CLOCK_CLASS = "h-3.5 w-3.5 flex-none text-ink-subtle".freeze
  TABLE_PRICE_STACK_CLASS = "flex flex-col gap-0.5".freeze
  TABLE_PRICE_CLASS = "text-[15px] font-extrabold tabular-nums text-ink".freeze
  TABLE_PRICE_DISABLED_CLASS = "text-[15px] font-extrabold tabular-nums text-ink-subtle".freeze
  TABLE_UNPRICED_CLASS = "text-[13px] font-bold text-ink-muted".freeze
  TABLE_UNPRICED_DISABLED_CLASS = "text-[13px] font-bold text-ink-subtle".freeze
  TABLE_HIDDEN_HINT_CLASS = "text-[11px] font-semibold text-ink-subtle".freeze
  STATUS_PILL_CLASS = "rounded-full px-2.5 py-1 text-[11px] font-extrabold whitespace-nowrap".freeze
  TABLE_ACTIVE_PILL_CLASS = "#{STATUS_PILL_CLASS} bg-(--theme-accent-soft) text-(--theme-accent-soft-ink)".freeze
  TABLE_DISABLED_PILL_CLASS = "#{STATUS_PILL_CLASS} bg-surface-3 text-ink-muted".freeze
  TABLE_ACTION_CELL_CLASS = "flex justify-end gap-1.5".freeze
  TABLE_EDIT_CLASS = "grid h-10 w-10 place-items-center rounded-[9px] border border-line bg-surface text-ink-muted hover:bg-surface-2".freeze
  TABLE_ACTIVATION_CLASS = "#{TABLE_EDIT_CLASS} cursor-pointer".freeze
  CARD_ACTIVATION_CLASS = "relative z-10 grid h-11 w-11 cursor-pointer place-items-center rounded-[10px] border border-line bg-surface text-ink-muted hover:bg-surface-2".freeze
  ACTION_ICON_CLASS = "h-[17px] w-[17px] flex-none".freeze

  def initialize(tenant:, branding:, services:, current_section:, subtitle:)
    @tenant = tenant
    @branding = branding
    @services = services
    @current_section = current_section
    @subtitle = subtitle
  end

  def view_template
    render Views::Layouts::Application.new(title: "#{TITLE} · #{@tenant.name}", branding: @branding, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::Owner::SectionTabs.new(current_section: @current_section)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: PAGE_CLASS) do
        render_heading
        @services.empty? ? render_empty_state : render_catalog
      end
    end
  end

  private

  def render_heading
    div(class: HEADING_BLOCK_CLASS) do
      h1(class: HEADING_CLASS) { TITLE }
      render_new_action if @services.any?
      p(class: SUBTITLE_CLASS) { SUBTITLE }
    end
  end

  def render_empty_state
    div(class: EMPTY_CLASS) do
      h2(class: EMPTY_TITLE_CLASS) { EMPTY_TITLE }
      p(class: EMPTY_BODY_CLASS) { EMPTY_BODY }
      a(href: new_owner_service_path, class: ACTION_CLASS) { FIRST_LABEL }
    end
  end

  def render_new_action
    a(href: new_owner_service_path, class: ACTION_CLASS, aria_label: NEW_ACCESSIBLE_LABEL) do
      render_plus_icon
      span do
        plain NEW_LABEL
        span(class: "hidden lg:inline") { NEW_SUFFIX }
      end
    end
  end

  def render_plus_icon
    render Components::Icon.new(:plus, stroke_width: "2.5", class: PLUS_ICON_CLASS)
  end

  def render_catalog
    render_table
    render_list
  end

  def render_table
    div(class: TABLE_CLASS, data: { service_table: true }) do
      render_table_header
      @services.each { |service| render_table_row(service) }
    end
  end

  def render_table_header
    div(class: TABLE_HEADER_CLASS) do
      span(class: TABLE_HEADER_LABEL_CLASS) { COLUMN_SERVICE }
      span(class: TABLE_HEADER_LABEL_CLASS) { COLUMN_DURATION }
      span(class: TABLE_HEADER_LABEL_CLASS) { COLUMN_PRICE }
      span(class: TABLE_HEADER_LABEL_CLASS) { COLUMN_SITUATION }
      span
    end
  end

  def render_table_row(service)
    div(class: service.active? ? TABLE_ROW_CLASS : TABLE_ROW_DISABLED_CLASS) do
      render_table_identity(service)
      render_table_duration(service)
      render_table_price(service)
      render_table_status(service)
      render_table_action(service)
    end
  end

  def render_table_identity(service)
    div(class: TABLE_NAME_CELL_CLASS) do
      span(class: service.active? ? TABLE_NAME_CLASS : TABLE_NAME_DISABLED_CLASS) { service.name }
      span(class: TABLE_DESCRIPTION_CLASS) { service.description } if service.description.present?
    end
  end

  def render_table_duration(service)
    span(class: service.active? ? TABLE_DURATION_CLASS : TABLE_DURATION_DISABLED_CLASS) do
      render_table_clock
      plain ::Service::Duration.minutes_label(service.duration_minutes)
    end
  end

  def render_table_clock
    render Components::Icon.new(:clock, class: TABLE_CLOCK_CLASS)
  end

  def render_table_price(service)
    if service.price_cents.present?
      div(class: TABLE_PRICE_STACK_CLASS, data: { table_price: true }) do
        span(class: service.active? ? TABLE_PRICE_CLASS : TABLE_PRICE_DISABLED_CLASS) { price(service) }
        span(class: TABLE_HIDDEN_HINT_CLASS) { HIDDEN_PRICE_LABEL } if service.price_hidden?
      end
    else
      span(class: TABLE_PRICE_CLASS, data: { table_price: true }) do
        span(class: service.active? ? TABLE_UNPRICED_CLASS : TABLE_UNPRICED_DISABLED_CLASS) { price(service) }
      end
    end
  end

  def render_table_status(service)
    div do
      span(class: service.active? ? TABLE_ACTIVE_PILL_CLASS : TABLE_DISABLED_PILL_CLASS, data: { status: true }) do
        service.active? ? ACTIVE_LABEL : DISABLED_LABEL
      end
    end
  end

  def render_table_action(service)
    div(class: TABLE_ACTION_CELL_CLASS) do
      a(href: edit_owner_service_path(service), aria_label: "Editar #{service.name}", class: TABLE_EDIT_CLASS) do
        render_table_pencil
      end
      render_activation(service, TABLE_ACTIVATION_CLASS)
    end
  end

  def render_table_pencil
    render Components::Icon.new(:pen_line, class: ACTION_ICON_CLASS)
  end

  def render_activation(service, button_class)
    if service.active?
      render_activation_button(service, method: :delete, icon: :power, label: I18n.t("owner.services.index.deactivate", name: service.name), button_class: button_class)
    else
      render_activation_button(service, method: :post, icon: :rotate_ccw, label: I18n.t("owner.services.index.activate", name: service.name), button_class: button_class)
    end
  end

  def render_activation_button(service, method:, icon:, label:, button_class:)
    button_to(owner_service_activation_path(service), method: method, class: button_class, aria: { label: label }) do
      render Components::Icon.new(icon, class: ACTION_ICON_CLASS)
    end
  end

  def render_list
    ul(class: LIST_CLASS, data: { catalog: true }) do
      @services.each { |service| render_service(service) }
    end
  end

  def render_service(service)
    render Components::Service::Card.new(
      service: service,
      href: edit_owner_service_path(service),
      badges: badges_for(service),
      description: service.description
    ) do
      div(class: CARD_SIDE_CLASS) do
        span(class: service.active? ? PRICE_CLASS : DISABLED_PRICE_CLASS, data: { price: true }) { price(service) }
        render_activation(service, CARD_ACTIVATION_CLASS)
      end
    end
  end

  def badges_for(service)
    [
      (Components::Badge.new(text: DISABLED_LABEL, tone: :muted, size: :compact) unless service.active?),
      (Components::Badge.new(text: HIDDEN_PRICE_LABEL, tone: :muted, size: :compact) if service.price_hidden?)
    ].compact
  end

  def price(service) = ::Service::Price.label(service.price_cents)
end
