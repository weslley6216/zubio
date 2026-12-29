class Components::Owner::Service::Fields < Components::Base
  include Components::Form::Styles

  NAME_LABEL = "Nome".freeze
  DESCRIPTION_LABEL = "Descrição (opcional)".freeze
  DURATION_LABEL = "Duração (minutos)".freeze
  DURATION_HINT = "Múltiplos de #{::Service::DURATION_STEP_MINUTES} minutos, até #{::Service::MAX_DURATION_MINUTES.minutes.in_hours.to_i} horas.".freeze
  PRICE_LABEL = "Preço (R$, opcional)".freeze
  PRICE_HINT = "Em reais, com vírgula nos centavos: 90,00. Sem preço fixo? Deixe em branco: o cliente vê \"sob consulta\".".freeze
  DURATION_HINT_ID = "service-duration-hint".freeze
  PRICE_HINT_ID = "service-price-hint".freeze
  DESCRIPTION_ROWS = 3
  ROW_CLASS = "flex min-w-0 gap-2.5 lg:order-3".freeze
  ONBOARDING_LABEL = "block mb-1.5 text-[12px] leading-[normal] font-bold text-ink-muted".freeze
  ONBOARDING_DURATION_LABEL = "Duração".freeze
  ONBOARDING_PRICE_LABEL = "Preço".freeze
  ONBOARDING_CONTROL = "h-12 w-full rounded-[10px] border border-line-strong bg-surface px-3.5 text-base font-bold text-ink placeholder:font-normal placeholder:text-ink-subtle #{REFUSED}".freeze
  ONBOARDING_FIELD_BOX = "flex min-h-12 items-center rounded-[10px] border border-line-strong bg-surface px-3.5 text-base font-bold text-ink".freeze
  ONBOARDING_BOX_INPUT = "min-w-0 flex-1 bg-transparent focus:outline-none".freeze
  ONBOARDING_AFFIX = "text-[16px] leading-[normal] font-semibold text-ink-muted".freeze
  DURATION_ERROR_ID = "service_duration-error".freeze
  NAME_ERROR_ID = "service_name-error".freeze
  SHOW_PRICE_LABEL = "Exibir o preço na página".freeze
  SHOW_PRICE_ROW_CLASS = "flex items-center gap-2 text-sm font-medium text-ink".freeze

  def initialize(service:, onboarding: false)
    @service = service
    @onboarding = onboarding
  end

  def view_template
    render_name_field
    render_description_field unless @onboarding
    if @onboarding
      div(class: ROW_CLASS, data: { fields_row: true }) do
        render_duration_field
        render_price_field
      end
      render_onboarding_duration_error
    else
      render_duration_field
      render_price_field
      render_show_price_field
    end
  end

  private

  def render_name_field
    render_field(:name, NAME_LABEL, wrapper_class: name_wrapper_class) do |id, described_by, invalid|
      input(type: "text", id: id, name: field_name(:name), value: @service.name, required: !@onboarding,
        maxlength: ::Service::NAME_MAX_LENGTH, autocomplete: name_autocomplete, aria_invalid: ("true" if invalid),
        **described_by_attrs(described_by), **target_attrs("serviceName"), class: name_control)
      render_onboarding_name_error if @onboarding
    end
  end

  def render_onboarding_name_error
    p(id: NAME_ERROR_ID, class: Components::Form::Errors::LINE_CLASS, hidden: true, role: "alert",
      data: { onboarding_target: "serviceNameError" }) { ::Service::NAME_REQUIRED_MESSAGE }
  end

  def render_onboarding_duration_error
    p(id: DURATION_ERROR_ID, class: "#{Components::Form::Errors::LINE_CLASS} lg:order-4 lg:col-span-2", hidden: true, role: "alert",
      data: { onboarding_target: "serviceDurationError" }) { ::Service::DURATION_GUIDANCE_MESSAGE }
  end

  def render_description_field
    render_field(:description, DESCRIPTION_LABEL) do |id, described_by, invalid|
      textarea(id: id, name: field_name(:description), rows: DESCRIPTION_ROWS, maxlength: ::Service::DESCRIPTION_MAX_LENGTH,
        aria_invalid: ("true" if invalid), **described_by_attrs(described_by), class: TEXTAREA) { @service.description }
    end
  end

  def render_duration_field
    render_field(:duration_minutes, duration_label, hint: duration_hint, hint_id: DURATION_HINT_ID, wrapper_class: row_field_class(:duration_minutes)) do |id, described_by, invalid|
      if @onboarding
        render_onboarding_duration_input(id, described_by)
      else
        render_catalog_duration_input(id, described_by, invalid)
      end
    end
  end

  def render_onboarding_duration_input(id, described_by)
    div(class: ONBOARDING_FIELD_BOX, data: { onboarding_target: "serviceDurationBox" }) do
      input(type: "text", id: id, name: field_name(:duration_minutes), value: @service.duration_minutes,
        inputmode: "numeric", **described_by_attrs(described_by), **target_attrs("serviceDuration"), class: ONBOARDING_BOX_INPUT)
      span(class: ONBOARDING_AFFIX) { "min" }
    end
  end

  def render_catalog_duration_input(id, described_by, invalid)
    input(type: "number", id: id, name: field_name(:duration_minutes), value: @service.duration_minutes,
      required: true, min: ::Service::MIN_DURATION_MINUTES, max: ::Service::MAX_DURATION_MINUTES, step: ::Service::DURATION_STEP_MINUTES,
      aria_invalid: ("true" if invalid), **described_by_attrs(described_by), class: CONTROL)
  end

  def render_price_field
    render_field(:price, price_label, hint: price_hint, hint_id: PRICE_HINT_ID, error_attribute: :price_cents, wrapper_class: row_field_class(:price)) do |id, described_by, invalid|
      if @onboarding
        render_onboarding_price_input(id, described_by)
      else
        render_catalog_price_input(id, described_by, invalid)
      end
    end
  end

  def render_onboarding_price_input(id, described_by)
    div(class: ONBOARDING_FIELD_BOX) do
      span(class: "#{ONBOARDING_AFFIX} mr-2") { "R$" }
      input(type: "text", id: id, name: field_name(:price), value: @service.price,
        inputmode: "decimal", **described_by_attrs(described_by), **target_attrs("servicePrice"), class: ONBOARDING_BOX_INPUT)
    end
  end

  def render_catalog_price_input(id, described_by, invalid)
    input(type: "text", id: id, name: field_name(:price), value: @service.price,
      inputmode: "decimal", aria_invalid: ("true" if invalid), **described_by_attrs(described_by), class: CONTROL)
  end

  def render_show_price_field
    div(data: { field: "show_price" }) do
      label(class: SHOW_PRICE_ROW_CLASS) do
        input(type: "hidden", name: field_name(:show_price), value: "0")
        input(type: "checkbox", name: field_name(:show_price), value: "1", checked: @service.show_price?, class: CHECKBOX)
        plain SHOW_PRICE_LABEL
      end
    end
  end

  def row_field_class(attribute)
    return unless @onboarding

    width = attribute == :duration_minutes ? "lg:w-[110px] xl:w-[140px]" : "lg:w-[110px] xl:w-[150px]"
    "min-w-0 flex-1 lg:flex-none #{width}"
  end

  def name_wrapper_class
    "lg:order-2 lg:col-span-2" if @onboarding
  end

  def label_class = @onboarding ? ONBOARDING_LABEL : LABEL

  def name_control = @onboarding ? ONBOARDING_CONTROL : CONTROL
  def name_autocomplete = @onboarding ? "off" : nil

  def duration_label = @onboarding ? ONBOARDING_DURATION_LABEL : DURATION_LABEL
  def price_label = @onboarding ? ONBOARDING_PRICE_LABEL : PRICE_LABEL

  def duration_hint
    DURATION_HINT unless @onboarding
  end

  def price_hint
    PRICE_HINT unless @onboarding
  end

  def render_field(attribute, label_text, hint: nil, hint_id: nil, error_attribute: attribute, wrapper_class: nil)
    div(class: wrapper_class, data: { field: attribute.to_s }) do
      field_id = "service_#{attribute}"
      error_id = "service_#{attribute}_error"
      errors = @service.errors[error_attribute]
      label(for: field_id, class: label_class) { label_text }
      yield(field_id, described_by_ids(hint ? hint_id : nil, errors.any? ? error_id : nil), errors.any?)
      p(id: hint_id, class: HINT) { hint } if hint
      render Components::Form::Errors.new(messages: errors, id: error_id)
    end
  end

  def described_by_ids(*ids) = ids.compact.join(" ").presence

  def described_by_attrs(described_by) = described_by ? { aria: { describedby: described_by } } : {}

  def target_attrs(target) = @onboarding ? { data: { onboarding_target: target } } : {}

  def field_name(attribute)
    "service[#{attribute}]" unless @onboarding
  end
end
