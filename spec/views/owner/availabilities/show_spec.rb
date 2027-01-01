require "rails_helper"

RSpec.describe Views::Owner::Availabilities::Show, type: :component do
  it "pinta a prévia só com tokens de tema" do
    tenant = create(:tenant, name: "Mary Sombracelhas")
    professional = build(:professional, tenant: tenant)
    branding = build(:branding, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    day = Date.current

    html = Nokogiri::HTML5(render_phlex(described_class.new(
      tenant: tenant, branding: branding, professional: professional, services: [ service ], service: service,
      published: true, current_section: :working_hours, subtitle: "Horários · Prévia",
      days: Appointment.booking_window.to_a, reasons: { day => :bookable }, selected_day: day,
      slots: [ day.in_time_zone.change(hour: 9) ], taken_slots: [], reason: :bookable,
      reason_messages: Components::Client::Bookings::Grid::REASON_MESSAGES
    ))).at_css("body").to_html

    expect(html).to include("bg-surface")
    expect(html).to include("text-ink")
    expect(html).to include("text-(--theme-on-accent)")
    expect(html).not_to match(/#[0-9a-f]{6}/i)
    expect(html).not_to include("rgb(")
    expect(html).not_to include("text-white")
  end

  it "mostra o convite do catálogo sem serviço" do
    tenant = create(:tenant, name: "Mary Sombracelhas")
    professional = build(:professional, tenant: tenant)
    branding = build(:branding, tenant: tenant)

    html = render_phlex(described_class.new(
      tenant: tenant, branding: branding, professional: professional, services: [], service: nil,
      published: false, current_section: :working_hours, subtitle: "Horários · Prévia"
    ))

    expect(html).to include(Views::Owner::Services::Index::FIRST_LABEL)
    expect(html).to include(%(href="#{Rails.application.routes.url_helpers.new_owner_service_path}"))
    expect(html).not_to include("data-slots")
  end

  it "mostra o convite de expediente sem publicação" do
    tenant = create(:tenant, name: "Mary Sombracelhas")
    professional = build(:professional, tenant: tenant)
    branding = build(:branding, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)

    html = render_phlex(described_class.new(
      tenant: tenant, branding: branding, professional: professional, services: [ service ], service: service,
      published: false, current_section: :working_hours, subtitle: "Horários · Prévia"
    ))

    expect(html).to include(I18n.t("owner.availabilities.unpublished_cta"))
    expect(html).to include(%(href="#{Rails.application.routes.url_helpers.edit_owner_working_hours_path}"))
    expect(html).not_to include("data-slots")
  end
end
