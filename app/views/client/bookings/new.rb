class Views::Client::Bookings::New < Views::Base
  BACK_LABEL = "Voltar".freeze

  PAGE_CLASS = Views::Client::Frame::PAGE
  HEADER_CLASS = Views::Client::Frame::HEADER
  BACK_CLASS = Views::Client::Frame::BACK
  BACK_ICON_CLASS = Views::Client::Frame::BACK_ICON
  NAME_CLASS = Views::Client::Frame::NAME

  def initialize(service:, tenant:, branding:, published:, days: [], reasons: {}, selected_day: nil, slots: [], taken_slots: [], reason: nil,
    selected_slot: nil, slot_taken: false, client_name: nil, client_phone: nil, name_errors: [], phone_errors: [], signed_in: false)
    @service = service
    @tenant = tenant
    @branding = branding
    @published = published
    @days = days
    @reasons = reasons
    @selected_day = selected_day
    @slots = slots
    @taken_slots = taken_slots
    @reason = reason
    @selected_slot = selected_slot
    @slot_taken = slot_taken
    @client_name = client_name
    @client_phone = client_phone
    @name_errors = name_errors
    @phone_errors = phone_errors
    @signed_in = signed_in
  end

  def view_template
    render Views::Layouts::Application.new(title: @tenant.name, branding: @branding, theme_bg: true) do
      div(class: PAGE_CLASS, data: { page: true, controller: "booking-steps", booking_steps_start_value: start_step }) do
        render_header
        render Components::Client::Bookings::Panel.new(
          service: @service, published: @published,
          days: @days, reasons: @reasons, selected_day: @selected_day, slots: @slots, taken_slots: @taken_slots,
          reason: @reason, selected_slot: @selected_slot, slot_taken: @slot_taken, client_name: @client_name,
          client_phone: @client_phone, name_errors: @name_errors, phone_errors: @phone_errors, signed_in: @signed_in
        )
      end
    end
  end

  private

  def start_step
    @published && !@signed_in && (@name_errors.any? || @phone_errors.any?) ? "data" : "schedule"
  end

  def render_header
    header(class: HEADER_CLASS) do
      a(href: establishment_path, class: BACK_CLASS, aria_label: BACK_LABEL, data: { action: "booking-steps#back" }) { render_back_icon }
      h1(class: NAME_CLASS) { @tenant.name }
    end
  end

  def render_back_icon
    render Components::Icon.new(:chevron_left, stroke_width: "2.5", class: BACK_ICON_CLASS)
  end
end
