class Owner::PanelController < Owner::BaseController
  self.panel_section = :panel
  self.panel_subtitle = Components::Owner::Header::PANEL_SUBTITLE

  def show
    appointments = Appointment.for_day(Date.current)

    render Views::Owner::Panel::Show.new(
      tenant: ActsAsTenant.current_tenant,
      branding: current_branding,
      owner_name: current_owner.name,
      host: ActsAsTenant.current_tenant.canonical_host,
      appointments: appointments,
      out_of_hours: out_of_hours(Date.current, appointments),
      tenant_has_appointment: Appointment.exists?
    )
  end

  private

  def out_of_hours(day, appointments)
    return Set.new unless current_owner.professional

    Professional::Availability.new(professional: current_owner.professional, dates: day..day).outside_hours(appointments).to_set
  end
end
