class Owner::AvailabilitiesController < Owner::BaseController
  self.panel_section = :working_hours
  self.panel_subtitle = "Horários · Prévia"

  def show
    service = Service.active.find(params[:service_id]) if params[:service_id]
    service ||= Service.active.ordered.first
    calendar = service && Professional::BookingCalendar.new(professional: current_owner.professional, service: service, day: params[:day])

    if service.nil?
      render screen(service: nil, published: false)
    elsif !calendar.published?
      render screen(service: service, published: false)
    elsif turbo_frame_request?
      render Components::Client::Bookings::Grid.new(**calendar.grid_attributes, reason_messages: reason_messages)
    else
      render screen(service: service, published: true, **calendar.schedule_attributes)
    end
  end

  private

  def reason_messages
    Components::Client::Bookings::Grid::REASON_MESSAGES.merge(day_off: I18n.t("owner.availabilities.closed_day"))
  end

  def screen(service:, published:, **attributes)
    Views::Owner::Availabilities::Show.new(
      tenant: ActsAsTenant.current_tenant,
      branding: current_branding,
      professional: current_owner.professional,
      services: Service.active.ordered.to_a,
      service: service,
      published: published,
      reason_messages: reason_messages,
      current_section: panel_section,
      subtitle: panel_subtitle,
      **attributes
    )
  end
end
