class Components::Owner::BrandQuestion::Name < Components::Base
  include Components::Form::Styles

  HEADING_ID = "form-heading".freeze
  TITLE = "Qual é o nome da sua marca?".freeze
  SUBTITLE = "É o nome que seus clientes vão ver na página de agendamento.".freeze
  NAME_LABEL = "Nome da marca".freeze
  COUNTER_SUFFIX = "de #{Tenant::NAME_MAX_LENGTH} caracteres".freeze
  ADDRESS_LABEL = "Seu endereço fica assim".freeze

  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink".freeze
  SUBTITLE_CLASS = "mt-4 text-sm leading-[1.55] text-ink-muted".freeze
  FIELD_CLASS = "mt-4".freeze
  COUNTER_CLASS = "mt-4 text-xs text-ink-subtle".freeze
  NAME_FIELD_CLASS = "h-[58px] w-full rounded-[14px] border-2 bg-surface px-4 text-[20px] font-bold tracking-[-0.01em] text-ink shadow-[0_2px_8px_rgba(44,108,176,0.12)] focus-visible:outline-none".freeze
  ADDRESS_CARD_CLASS = "mt-2 grid gap-2 rounded-[14px] border border-line bg-surface p-3".freeze
  ADDRESS_LABEL_CLASS = "#{SECTION_LABEL} text-ink-subtle".freeze
  ADDRESS_ROW_CLASS = "flex items-center gap-3".freeze
  ADDRESS_TEXT_CLASS = "grid min-w-0".freeze
  ADDRESS_NAME_CLASS = "truncate text-[15px] font-extrabold text-ink".freeze
  ADDRESS_HOST_CLASS = "truncate text-xs text-ink-muted".freeze

  def initialize(tenant:, branding:, deriving: false)
    @tenant = tenant
    @branding = branding
    @deriving = deriving
  end

  def view_template
    div(data: root_data) do
      h1(id: HEADING_ID, class: TITLE_CLASS) { TITLE }
      p(class: SUBTITLE_CLASS) { SUBTITLE }
      render_field
      @deriving ? render_derived_address : render_address
    end
  end

  private

  def root_data
    return { controller: "name-counter" } unless @deriving

    { controller: "name-counter brand-address", brand_address_suffix_value: Tenant::PLATFORM_HOST,
      brand_address_max_length_value: Tenant::SUBDOMAIN_LENGTH.max }
  end

  def render_field
    div(class: FIELD_CLASS) do
      label(for: "tenant_name", class: "sr-only") { NAME_LABEL }
      input(type: "text", id: "tenant_name", name: "tenant[name]", value: @tenant.name, required: !@deriving, autocomplete: "off",
        maxlength: Tenant::NAME_MAX_LENGTH, class: "#{NAME_FIELD_CLASS} #{@deriving ? "border-zubio" : "border-brand-600"}", data: field_data)
      p(class: COUNTER_CLASS, data: { "name-counter-target": "readout", max: Tenant::NAME_MAX_LENGTH }) { counter_text }
      render_brand_name_error if @deriving
      render Components::Form::Errors.new(messages: @tenant.errors[:name])
    end
  end

  def render_brand_name_error
    p(id: "tenant_name-error", class: "mt-1 text-sm text-danger", hidden: true, role: "alert",
      data: { onboarding_target: "brandNameError" }) { Tenant::NAME_REQUIRED_MESSAGE }
  end

  def field_data
    return { "name-counter-target": "field", action: "input->name-counter#count" } unless @deriving

    { "name-counter-target": "field", "brand-address-target": "name",
      action: "input->name-counter#count input->brand-address#render input->onboarding#paintIdentity" }
  end

  def render_address
    div(class: ADDRESS_CARD_CLASS) do
      span(class: ADDRESS_LABEL_CLASS) { ADDRESS_LABEL }
      div(class: ADDRESS_ROW_CLASS) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :medium)
        div(class: ADDRESS_TEXT_CLASS) do
          span(class: ADDRESS_NAME_CLASS) { @tenant.name }
          span(class: ADDRESS_HOST_CLASS) { @tenant.canonical_host }
        end
      end
    end
  end

  def render_derived_address
    div(class: ADDRESS_CARD_CLASS) do
      span(class: ADDRESS_LABEL_CLASS) { ADDRESS_LABEL }
      div(class: ADDRESS_ROW_CLASS) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :address, tone: :platform)
        div(class: ADDRESS_TEXT_CLASS) do
          span(class: ADDRESS_NAME_CLASS, data: { "brand-address-target": "namePreview" }) { @tenant.name }
          span(class: ADDRESS_HOST_CLASS, data: { "brand-address-target": "address" }) { Tenant::PLATFORM_HOST }
        end
      end
    end
  end

  def counter_text = "#{@tenant.name.to_s.length} #{COUNTER_SUFFIX}"
end
