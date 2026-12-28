class Client::BookingsController < Client::BaseController
  RATE_LIMIT_ALERT = "Muitas tentativas. Tente novamente em instantes.".freeze
  STALE_FORM_ALERT = "A página ficou desatualizada. Confira o horário e confirme de novo.".freeze

  rescue_from ActionController::InvalidAuthenticityToken, with: :render_stale_form

  rate_limit to: 10, within: 1.minute, only: :create, name: "booking",
    with: -> { redirect_to new_client_service_booking_path(params[:service_id]), alert: RATE_LIMIT_ALERT }

  def show
    redirect_to new_client_service_booking_path(params[:service_id])
  end

  def new
    service = Service.active.find(params[:service_id])
    tenant = ActsAsTenant.current_tenant
    calendar = current_professional && Professional::BookingCalendar.new(
      professional: current_professional, service: service,
      day: (parsed_starts_at&.to_date || params[:day]), requested_slot: parsed_starts_at
    )

    unless calendar&.published?
      if turbo_frame_request_id == Components::Client::Bookings::PanelFrame::FRAME_ID
        return render Components::Client::Bookings::PanelFrame.new(panel: Components::Client::Bookings::Panel.new(
          service: service, published: false, embedded: true
        ))
      end

      return render Views::Client::Bookings::New.new(service: service, tenant: tenant, branding: current_branding, published: false)
    end

    case turbo_frame_request_id
    when Components::Client::Bookings::Grid::FRAME_ID
      render Components::Client::Bookings::Grid.new(**calendar.grid_attributes)
    when Components::Client::Bookings::PanelFrame::FRAME_ID
      render Components::Client::Bookings::PanelFrame.new(panel: Components::Client::Bookings::Panel.new(
        service: service, published: true, embedded: true, signed_in: current_client.present?, **calendar.schedule_attributes
      ))
    else
      render Views::Client::Bookings::New.new(
        service: service, tenant: tenant, branding: current_branding, published: true,
        signed_in: current_client.present?, **calendar.screen_attributes
      )
    end
  end

  def create
    service = Service.active.find(params[:service_id])
    professional = current_professional
    starts_at = parsed_starts_at
    tenant = ActsAsTenant.current_tenant
    result = Appointment.book(professional: professional, service: service, starts_at: starts_at,
      client: current_client, client_name: params[:name].to_s, client_phone: params[:phone].to_s)

    if result.success?
      notify_owner(result.value)
      notify_client(result.value) if current_client
      return redirect_to client_receipt_path(result.value.cancel_token), status: :see_other
    end

    calendar = professional && Professional::BookingCalendar.new(
      professional: professional, service: service, day: starts_at&.to_date,
      selected_slot: (starts_at if result.reason == :invalid_client)
    )

    if result.reason == :taken
      return render Views::Client::Bookings::Race.new(
        tenant: tenant, branding: current_branding, service: service, professional: professional,
        client_name: current_client&.name || params[:name].to_s,
        client_phone: current_client&.phone_display || Client.phone_display(params[:phone]),
        **calendar.race_attributes(starts_at)
      ), status: :unprocessable_content
    end

    unless calendar&.published?
      return render Views::Client::Bookings::New.new(service: service, tenant: tenant, branding: current_branding, published: false),
        status: :unprocessable_content
    end

    render Views::Client::Bookings::New.new(
      service: service, tenant: tenant, branding: current_branding, published: true,
      client_name: params[:name], client_phone: params[:phone],
      name_errors: result.record ? result.record.errors[:name] : [], phone_errors: result.record ? result.record.errors[:phone] : [],
      signed_in: current_client.present?, **calendar.screen_attributes
    ), status: :unprocessable_content
  end

  private

  def render_stale_form
    resolve_tenant
    return if performed?

    flash.now[:alert] = STALE_FORM_ALERT
    service = Service.active.find(params[:service_id])
    starts_at = parsed_starts_at
    tenant = ActsAsTenant.current_tenant
    calendar = current_professional && Professional::BookingCalendar.new(
      professional: current_professional, service: service, day: starts_at&.to_date, selected_slot: starts_at
    )

    unless calendar&.published?
      return render Views::Client::Bookings::New.new(service: service, tenant: tenant, branding: current_branding, published: false),
        status: :unprocessable_content
    end

    render Views::Client::Bookings::New.new(
      service: service, tenant: tenant, branding: current_branding, published: true,
      client_name: params[:name], client_phone: params[:phone], name_errors: [], phone_errors: [],
      signed_in: current_client.present?, **calendar.screen_attributes
    ), status: :unprocessable_content
  end

  def current_professional
    @current_professional ||= ActsAsTenant.current_tenant.professionals.active.first
  end

  def notify_owner(appointment)
    OwnerMailer.new_appointment(ActsAsTenant.current_tenant.id, appointment.id).deliver_later
  rescue StandardError => error
    Rails.logger.error("Owner notification failed for appointment #{appointment.id}: #{error.message}")
  end

  def notify_client(appointment)
    ClientMailer.booking_receipt(ActsAsTenant.current_tenant.id, appointment.id).deliver_later
  rescue StandardError => error
    Rails.logger.error("Client receipt failed for appointment #{appointment.id}: #{error.message}")
  end

  def parsed_starts_at
    Time.zone.iso8601(params[:starts_at].to_s)
  rescue ArgumentError, TypeError
    nil
  end
end
