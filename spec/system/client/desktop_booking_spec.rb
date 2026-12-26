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
      expect(page).to have_css("[data-panel-title]", text: "AGENDAR · CORTE")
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
      click_button "Confirmar Ter 08 · 10:00"
    end

    expect(page).to have_css("[data-receipt]")
  end

  it "lays every period out in one grid without tabs and takes an afternoon time" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "10:00", closes_at: "14:00")
    create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    emulate_desktop_screen
    visit "http://#{tenant.subdomain}.zubio.com.br/"

    within("turbo-frame#booking") do
      expect(page).to have_css("[data-slot]", count: 4)
      expect(page.all("[data-slot]").map(&:text)).to eq([ "10:00", "11:00", "12:00", "13:00" ])
      expect(page).to have_css("[data-period-tabs]", visible: :hidden)
      find("[data-slot][data-time='13:00']").click
      expect(page).to have_button("Confirmar Ter 08 · 13:00")
    end
  end

  it "numbers the panel from the day and names the chosen service in its title" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1440)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    find("turbo-frame#booking [data-slot]", match: :first).click

    within("turbo-frame#booking") do
      expect(find("[data-panel-title]").text).to eq("AGENDAR · CORTE")
      expect(page).to have_text(/1\s*Dia.*2\s*Horário.*3\s*Seus dados/m)
      expect(page).to have_no_css("[data-price]")
      expect(find("[data-field='name']").evaluate_script("this.getBoundingClientRect().top")).to eq(find("[data-field='phone']").evaluate_script("this.getBoundingClientRect().top"))
    end
  end

  it "asks for a time on the inert button until one is picked, and again after the day changes" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 4 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)
    visit "http://#{tenant.subdomain}.zubio.com.br/"
    expect(page).to have_button("Escolha um horário", disabled: true)
    find("turbo-frame#booking [data-slot][data-time='09:00']").click
    expect(page).to have_button("Confirmar Ter 08 · 09:00")

    find("turbo-frame#booking a[data-day='2026-09-10']").click

    expect(page).to have_button("Escolha um horário", disabled: true)
    find("turbo-frame#booking [data-slot][data-starts-at^='2026-09-10T09:00']").click
    expect(page).to have_button("Confirmar Qui 10 · 09:00")
  end

  it "leaves no skeleton animating over the loaded panel" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { expect(page).to have_css("[data-slots]") }

    skeleton = "document.querySelector('turbo-frame#booking > div > [data-skeleton]')"
    expect(page.evaluate_script("#{skeleton}.children.length")).to be_positive
    expect(page.evaluate_script("getComputedStyle(#{skeleton}).animationName")).to eq("none")
  end

  it "stays on the showcase when another day is picked in the panel" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)
    visit "http://#{tenant.subdomain}.zubio.com.br/"

    find("turbo-frame#booking a[data-day='2026-09-10']").click

    expect(page).to have_css("turbo-frame#booking [data-slot][data-starts-at^='2026-09-10']")
    expect(page).to have_current_path(establishment_path)
  end

  it "keeps the ring on the loaded service when the window shrinks and grows back" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Barba")
    create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)
    visit "http://#{tenant.subdomain}.zubio.com.br/"
    click_on "Corte"
    within("turbo-frame#booking") { expect(page).to have_css("[data-panel-title]", text: "AGENDAR · CORTE") }

    emulate_desktop_screen(width: 800)
    expect(page).to have_no_css("[data-catalog] li[class*='ring-']")
    emulate_desktop_screen(width: 1280)

    expect(page).to have_css("[data-catalog] li[class*='ring-']", text: "Corte")
    expect(page).to have_no_css("[data-catalog] li[class*='ring-']", text: "Barba")
  end

  it "keeps the catalog tiles at their artboard height beside a taller panel" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte", duration_minutes: 30)
    emulate_desktop_screen(width: 1440)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { expect(page).to have_css("[data-slots]") }

    expect(page.evaluate_script("document.querySelector('[data-catalog] li').getBoundingClientRect().height")).to eq(150)
    expect(page.evaluate_script("document.querySelector('[data-catalog]').getBoundingClientRect().top - document.querySelector('main h1:last-of-type').getBoundingClientRect().bottom")).to be < 40
  end

  it "lines the confirm button up with the panel cards and leaves room above it" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte", duration_minutes: 30)
    emulate_desktop_screen(width: 1440)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { expect(page).to have_css("[data-slots]") }

    grid, button = page.evaluate_script(<<~JS)
      ["turbo-frame#booking-grid > div", "turbo-frame#booking [data-confirm-bar]"].map((selector) => {
        const box = document.querySelector(selector).getBoundingClientRect()
        return { left: box.left, width: box.width, top: box.top, bottom: box.bottom }
      })
    JS
    expect(button.slice("left", "width")).to eq(grid.slice("left", "width"))
    expect(button["width"]).to eq(460)
    expect(button["top"] - grid["bottom"]).to be >= 12
  end

  it "keeps the summary bar inside the frame of the standalone booking page" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    service = create(:service, tenant: tenant, name: "Corte")
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page).to have_css("[data-summary-prompt]", text: "Escolha um horário")
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const grid = document.querySelector("turbo-frame#booking-grid > div").getBoundingClientRect()
        return document.querySelector("[data-confirm-bar]").getBoundingClientRect().right <= grid.right
      })()
    JS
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
