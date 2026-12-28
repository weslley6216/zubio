class Owner::AppointmentsController < Owner::BaseController
  self.panel_section = :agenda
  self.panel_subtitle = "Agenda"

  def index
    render_agenda(day: selected_day)
  end

  def show
    appointment = Appointment.includes(:client, :service).find(params[:id])
    render_agenda(day: appointment.starts_at.to_date, selected: appointment, selected_visit_number: appointment.visit_number)
  end

  def new
    service = Service.active.find(params[:service_id]) if params[:service_id]
    service ||= Service.active.ordered.first
    tenant = ActsAsTenant.current_tenant
    professional = current_owner.professional
    services = Service.active.ordered.to_a
    calendar = service && Professional::BookingCalendar.new(professional: professional, service: service, day: params[:day])

    unless calendar&.published?
      return render Views::Owner::Appointments::New.new(
        tenant: tenant, branding: current_branding, professional: professional, services: services, service: service, published: false
      )
    end

    if turbo_frame_request?
      render Components::Client::Bookings::Grid.new(**calendar.grid_attributes)
    else
      render Views::Owner::Appointments::New.new(
        tenant: tenant, branding: current_branding, professional: professional, services: services, service: service, published: true,
        **calendar.schedule_attributes
      )
    end
  end

  def create
    service = Service.active.find(params[:service_id])
    professional = current_owner.professional
    starts_at = parsed_starts_at
    client = Client.find(params[:client_id]) if params[:client_id].present?
    result = Appointment.book(professional: professional, service: service, starts_at: starts_at,
      client: client, client_name: params[:name].to_s, client_phone: params[:phone].to_s)

    return redirect_to owner_appointment_path(result.value) if result.success?

    calendar = Professional::BookingCalendar.new(professional: professional, service: service, day: starts_at&.to_date)

    if result.reason == :taken
      return render Views::Owner::Appointments::Race.new(
        tenant: ActsAsTenant.current_tenant, branding: current_branding, service: service, professional: professional,
        client_id: client&.id, client_name: client&.name || params[:name].to_s, client_phone: client&.phone_display || params[:phone].to_s,
        **calendar.race_attributes(starts_at)
      ), status: :unprocessable_content
    end

    tenant = ActsAsTenant.current_tenant
    services = Service.active.ordered.to_a

    unless calendar&.published?
      return render Views::Owner::Appointments::New.new(
        tenant: tenant, branding: current_branding, professional: professional, services: services, service: service, published: false
      ), status: :unprocessable_content
    end

    render Views::Owner::Appointments::New.new(
      tenant: tenant, branding: current_branding, professional: professional, services: services, service: service, published: true,
      **calendar.schedule_attributes
    ), status: :unprocessable_content
  end

  private

  def parsed_starts_at
    Time.zone.iso8601(params[:starts_at].to_s)
  rescue ArgumentError, TypeError
    nil
  end

  def render_agenda(day:, selected: nil, selected_visit_number: nil)
    case turbo_frame_request_id
    when Components::Owner::AgendaDay::FRAME_ID
      appointments = Appointment.for_day(day)
      render Components::Owner::AgendaDay.new(tenant: ActsAsTenant.current_tenant, day: day,
        appointments: appointments, out_of_hours: out_of_hours(day, appointments),
        selected: selected, selected_visit_number: selected_visit_number)
    when Components::Owner::AppointmentDetail::FRAME_ID
      render Components::Owner::AppointmentDetailFrame.new(selected: selected, selected_visit_number: selected_visit_number)
    else
      appointments = Appointment.for_day(day)
      render Views::Owner::Appointments::Index.new(
        tenant: ActsAsTenant.current_tenant,
        branding: current_branding,
        day: day,
        days: Appointment.booking_window.to_a,
        closed_days: closed_days,
        appointments: appointments,
        out_of_hours: out_of_hours(day, appointments),
        selected: selected,
        selected_visit_number: selected_visit_number,
        current_section: panel_section,
        subtitle: panel_subtitle
      )
    end
  end

  def closed_days
    return [] unless current_owner.professional

    Professional::Availability.new(professional: current_owner.professional, dates: Appointment.booking_window).closed_dates
  end

  def selected_day
    Date.iso8601(params[:day].to_s)
  rescue ArgumentError
    Date.current
  end
end
