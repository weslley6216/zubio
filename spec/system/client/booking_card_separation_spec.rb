require "rails_helper"

RSpec.describe "Public booking card separation", type: :system, js: true do
  it "shows the service card and the time grid apart from a light tinted background, fitting the phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant, brand_background: "#F6EEF2", brand_600: "#A88638")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    background = Branding::ColorScale.new(computed_hex("[data-page]", "backgroundColor"))
    grid = Branding::ColorScale.new(computed_hex("turbo-frame#booking-grid > div", "backgroundColor"))
    service_card_rgb = find("[data-price]").find(:xpath, "..").evaluate_script("getComputedStyle(this).backgroundColor")
    service_card = Branding::ColorScale.new("#" + service_card_rgb.scan(/\d+/).first(3).map { |channel| channel.to_i.to_s(16).rjust(2, "0") }.join.upcase)
    expect(grid.contrast_against(background)).to be >= Branding::Tones::MIN_CARD_SEPARATION
    expect(service_card.contrast_against(background)).to be >= Branding::Tones::MIN_CARD_SEPARATION
    expect(page).to fit_the_phone_width
  end
end
