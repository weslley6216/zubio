require "rails_helper"

RSpec.describe "Public booking on a desktop screen", type: :system, js: true do
  it "lays the catalog and the schedule side by side, swapping the frame when another service is picked" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Barba", duration_minutes: 30)
    second_service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 40)
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    expect(page).to have_css("[data-catalog]")
    within("turbo-frame#booking") do
      expect(page).to have_css("[data-day-selector]")
      expect(page).to have_css("[data-slots]")
    end

    click_on second_service.name

    expect(page).to have_current_path(establishment_path)
    within("turbo-frame#booking") do
      expect(page).to have_text("Corte")
    end
  end

  it "hides the data step inside the panel for a signed-in client" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")
    client = create(:client, tenant: tenant, email: "ana@gmail.com")
    sign_in_client(client)
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    within("turbo-frame#booking") { expect(page).to have_no_css("input[name='name']") }
  end

  it "shows the name and phone fields inside the panel before confirming, without an account" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { find("[data-slot]", match: :first).click }

    within("turbo-frame#booking") do
      expect(page).to have_css("input[name='name']")
      expect(page).to have_css("input[name='phone']")
    end
  end

  it "lays the fourteen days out in seven columns inside the panel" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { expect(page).to have_css("[data-day-selector] [data-day]", count: 14) }

    tracks = page.evaluate_script(<<~JS)
      getComputedStyle(document.querySelector('turbo-frame#booking [data-day-selector]')).gridTemplateColumns.split(" ").length
    JS
    expect(tracks).to eq(7)
  end

  it "confirms the booking from the panel and lands on the receipt" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") do
      find("[data-slot][data-time='10:00']").click
      fill_in "name", with: "Ana Paula Ribeiro"
      fill_in "phone", with: "11988771234"
      click_button "Confirmar 10:00"
    end

    expect(page).to have_css("[data-receipt]")
  end

  it "keeps the catalog and the booking as two separate full-page screens on the phone" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    service = create(:service, tenant: tenant, name: "Corte")

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    expect(page).to have_no_css("turbo-frame#booking", visible: :visible)
    expect(page).to have_css("[data-catalog]")

    click_on service.name

    expect(page).to have_current_path(new_client_service_booking_path(service))
    expect(page).to have_css("header")
    expect(page).to have_css("[data-day-selector]")
    expect(page).to have_no_css("[data-catalog]")
    expect(page).to fit_the_phone_width
  end
end
