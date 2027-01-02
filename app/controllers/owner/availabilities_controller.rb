class Owner::AvailabilitiesController < Owner::BaseController
  self.panel_section = :working_hours
  self.panel_subtitle = "Horários · Prévia"

  def show
    services = Service.active.ordered.to_a
    service = params[:service_id] ? Service.active.find(params[:service_id]) : services.first
    calendar = service && Professional::BookingCalendar.new(professional: current_owner.professional, service: service, day: params[:day])

    if service.nil?
      render screen(services: services, service: nil, published: false)
    elsif !calendar.published?
      render screen(services: services, service: service, published: false)
    elsif turbo_frame_request?
      render Components::Client::Bookings::Grid.new(**calendar.grid_attributes, reason_messages: reason_messages)
    else
      render screen(services: services, service: service, published: true, **calendar.schedule_attributes)
    end
  end

  private

  def reason_messages
    Components::Client::Bookings::Grid::REASON_MESSAGES.merge(day_off: I18n.t("owner.availabilities.closed_day"))
  end

  def screen(services:, service:, published:, **attributes)
    Views::Owner::Availabilities::Show.new(
      tenant: ActsAsTenant.current_tenant,
      branding: current_branding,
      services: services,
      service: service,
      published: published,
      reason_messages: reason_messages,
      current_section: panel_section,
      subtitle: panel_subtitle,
      **attributes
    )
  end
end
