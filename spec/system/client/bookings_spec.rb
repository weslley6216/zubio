require "rails_helper"

RSpec.describe "Public booking interaction", type: :system, js: true do
  it "swaps the day's grid without reloading the page" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    wednesday = tuesday + 1
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 3, opens_at: "14:00", closes_at: "16:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    page.execute_script("window.__noReload = true")
    find("[data-day='#{wednesday.iso8601}']").click

    expect(page).to have_css("[data-day='#{wednesday.iso8601}'][aria-current='date']")
    expect(page.all("[data-slots] [data-slot]").map(&:text)).to eq([ "14:00", "15:00" ])
    expect(page.evaluate_script("window.__noReload")).to be(true)
  end

  it "swaps only the grid, keeping every other node" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    wednesday = tuesday + 1
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 3, opens_at: "14:00", closes_at: "16:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    page.execute_script(<<~JS)
      window.__kept = {
        header: document.querySelector("header"),
        days: document.querySelector("[data-day-selector]"),
        field: document.querySelector("[data-field='name']"),
        bar: document.querySelector("[data-confirm-bar]")
      }
    JS

    find("[data-day='#{wednesday.iso8601}']").trigger("click")

    expect(page).to have_css("[data-slots] [data-slot]", text: "14:00")
    expect(page.all("[data-slots] [data-slot]").map(&:text)).to eq([ "14:00", "15:00" ])
    expect(page.evaluate_script(<<~JS)).to be(true)
      Object.values(window.__kept).every((node) => document.contains(node))
    JS
    expect(page).to fit_the_phone_width
  end

  it "marks the tapped visible day without moving the strip" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    fourth_day = Date.current + 3
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    find("[data-day='#{fourth_day.iso8601}']").trigger("click")

    expect(page).to have_css("[data-day='#{fourth_day.iso8601}'][aria-current='date']")
    expect(page.evaluate_script("document.querySelector('[data-day-selector]').scrollLeft")).to eq(0)
  end

  it "keeps the strip scroll where the client left it" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    third_day = Date.current + 2
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"
    scroll_day_strip(40)
    scroll_before = page.evaluate_script("document.querySelector('[data-day-selector]').scrollLeft")

    find("[data-day='#{third_day.iso8601}']").trigger("click")

    expect(page.evaluate_script("document.querySelector('[data-day-selector]').scrollLeft")).to eq(scroll_before)
  end

  it "keeps the summary asking for a time until one is picked" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 6_000)
    [ 2, 4 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "12:00") }
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    find("[data-day='2026-09-10']").click

    expect(page).to have_css("[data-summary-prompt]", text: "Escolha um horário", visible: :visible)
    expect(page).to have_css("[data-summary-meta]", visible: :hidden)
  end

  it "pins the confirmation bar to the bottom of a short screen" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 180)
    create(:working_hour, tenant: tenant, professional: professional, weekday: Date.current.next_week(:tuesday).wday, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: Date.current.next_week(:tuesday).iso8601)}"

    expect(page).to have_css("[data-slots] [data-slot]", count: 1)
    expect(page.evaluate_script("Math.round(document.querySelector('[data-confirm-bar]').parentElement.getBoundingClientRect().bottom)")).to eq(page.evaluate_script("window.innerHeight"))
  end

  it "shows five days at a time on the phone, each a touch target" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page.evaluate_script(<<~JS)).to eq(5)
      (() => {
        const strip = document.querySelector('[data-day-selector]').getBoundingClientRect();
        return [...document.querySelectorAll('[data-day-selector] [data-day]')]
          .filter((day) => { const box = day.getBoundingClientRect(); return box.left >= strip.left && box.right <= strip.right + 0.5; }).length;
      })()
    JS
    expect(page.evaluate_script("document.querySelector('[data-slots] [data-slot]').getBoundingClientRect().height")).to be >= 44
  end

  it "fits two weeks of days inside the phone screen" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page).to have_css("[data-day-selector] [data-day]", count: 14)
    expect(page).to fit_the_phone_width
  end

  it "keeps the day picked at the end of the strip in view" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    last_day = Date.current + 13
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"
    scroll_day_strip(10000)

    find("[data-day='#{last_day.iso8601}']").click

    expect(page).to have_css("[data-day='#{last_day.iso8601}'][aria-current='date']")
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const strip = document.querySelector('[data-day-selector]').getBoundingClientRect();
        const day = document.querySelector('[aria-current=date]').getBoundingClientRect();
        return day.left >= strip.left && day.right <= strip.right;
      })()
    JS
  end

  it "lays both weeks out without sideways scrolling on a desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    emulate_desktop_screen(width: 1280, height: 800)

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page).to have_css("[data-day-selector] [data-day]", count: 14)
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const strip = document.querySelector('[data-day-selector]');
        const column = strip.closest('main').querySelector('[data-slots]').getBoundingClientRect();
        const box = strip.getBoundingClientRect();
        return strip.scrollWidth <= strip.clientWidth && box.left >= column.left && box.right <= column.right;
      })()
    JS
  end

  %w[light dark].each do |scheme|
    it "keeps the booking screen readable in #{scheme}" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      emulate_color_scheme(scheme)

      visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

      expect(opaque?("[data-page]")).to be(true)
      expect(contrast_against("header", "[data-page]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(opaque?("[data-slot]")).to be(true)
      expect(contrast_ratio("[data-slot]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(opaque?("[data-day][aria-disabled='true']")).to be(true)
      expect(opaque?("[data-price]")).to be(true)
      expect(contrast_ratio("[data-price]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(opaque?("[data-confirm-bar]")).to be(true)
      expect(contrast_ratio("[data-confirm-bar]")).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
    end
  end

  it "paints only the chosen day, the chosen time and the confirm button with the accent" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 7_000)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    find("[data-slot]", match: :first).click

    painted = page.evaluate_script(<<~JS)
      [...document.querySelectorAll("body *")]
        .filter((element) => element.offsetParent !== null && getComputedStyle(element).backgroundColor === "rgb(240, 97, 122)")
        .map((element) => element.matches("[data-day]") ? "day" : element.matches("[data-slot]") ? "slot" : element.matches("[data-confirm-bar]") ? "confirm" : element.outerHTML.slice(0, 80))
    JS
    expect(painted).to contain_exactly("day", "slot", "confirm")
  end

  it "outlines the selected slot when the accent is weak on the card, and not when it is strong" do
    weak_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: weak_tenant)
    weak_professional = create(:professional, tenant: weak_tenant)
    weak_service = create(:service, tenant: weak_tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: weak_tenant, professional: weak_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{weak_tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(weak_service, day: tuesday.iso8601)}"
    find("[data-slot]", match: :first).click

    expect(computed("[data-slot][aria-pressed='true']", "boxShadow")).to match(/rgb\(\d+, \d+, \d+\) 0px 0px 0px 2px/)

    strong_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    strong_professional = create(:professional, tenant: strong_tenant)
    strong_service = create(:service, tenant: strong_tenant, duration_minutes: 45)
    create(:working_hour, tenant: strong_tenant, professional: strong_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{strong_tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(strong_service, day: tuesday.iso8601)}"
    find("[data-slot]", match: :first).click

    expect(computed("[data-slot][aria-pressed='true']", "boxShadow")).to include("rgba(0, 0, 0, 0) 0px 0px 0px 2px")
  end

  it "reveals the data step with Google and WhatsApp once Continuar is tapped" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(page).to have_no_text("Continuar com o Google")

    find("[data-slot]", match: :first).click
    click_button "Continuar"

    expect(page).to have_link("Continuar com o Google")
    expect(page).to have_text("ou sem conta")
    expect(page).to have_field("name")
    expect(page).to have_field("phone")
  end

  it "masks the typed WhatsApp in the booking data step" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    find("[data-slot]", match: :first).click
    click_button "Continuar"

    fill_in "phone", with: "1198877123"

    expect(page).to have_field("phone", with: "(11) 9887-7123")
  end

  it "keeps the chosen time and the typed fields when going back from Seus dados" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    slot = find("[data-slot]", match: :first)
    slot_time = slot["data-time"]
    slot.click
    click_button "Continuar"
    fill_in "name", with: "Ana Paula Ribeiro"
    fill_in "phone", with: "11988771234"

    click_on "Voltar"

    expect(page).to have_css("[data-booking-step='schedule']", visible: :visible)
    expect(page).to have_css("[data-slot][data-time='#{slot_time}'][aria-pressed='true']")

    click_button "Continuar"

    expect(page).to have_field("name", with: "Ana Paula Ribeiro")
    expect(page).to have_field("phone", with: "(11) 98877-1234")
  end

  it "a day change clears the picked time and the summary" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 6_000)
    [ 2, 4 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "12:00") }
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click
    expect(page).to have_css("[data-confirm-bar]:not([disabled])")

    find("[data-day='2026-09-10']").trigger("click")

    expect(page).to have_no_css("[data-slot][aria-pressed='true']")
    expect(page).to have_css("[data-confirm-bar][disabled]")
    expect(page).to have_css("[data-summary-prompt]", text: "Escolha um horário", visible: :visible)
    expect(page).to have_css("[data-summary-meta]", visible: :hidden)
  end

  it "shows morning and afternoon tabs, opens the first with a free slot, and switches on tap" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 40)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "14:00", closes_at: "16:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(page).to have_css("[data-period-tab]", text: "Manhã · 3")
    expect(page).to have_css("[data-period-tab]", text: "Tarde · 3")
    expect(page).to have_no_css("[data-period-tab]", text: "Noite")
    expect(page).to have_css("[data-period][data-period-key='morning']", visible: :visible)
    expect(page).to have_css("[data-period][data-period-key='afternoon']", visible: :hidden)

    click_on "Tarde · 3"

    expect(page).to have_css("[data-period][data-period-key='afternoon']", visible: :visible)
    expect(page).to have_css("[data-period-tab][aria-pressed='true']", exact_text: "Tarde · 3", count: 1)
    expect(page).to have_css("[data-period][data-period-key='morning']", visible: :hidden)
  end

  it "advances the url with the day and restores the previous day on back" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    wednesday = tuesday + 1
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 3, opens_at: "14:00", closes_at: "16:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    find("[data-day='#{wednesday.iso8601}']").click

    expect(page).to have_css("[data-slots] [data-slot]", text: "14:00")
    expect(page).to have_current_path(new_client_service_booking_path(service, day: wednesday.iso8601))
    sleep 0.3
    page.go_back

    expect(page).to have_css("[data-slots] [data-slot]", text: "09:00")
    expect(page).to have_current_path(new_client_service_booking_path(service, day: tuesday.iso8601))
    expect(page.all("[data-slots] [data-slot]").map(&:text)).to eq([ "09:00", "10:00" ])
  end

  it "brings a day opened far down the strip into view" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    last_day = Date.current + 13

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: last_day.iso8601)}"

    expect(page).to have_css("[data-day='#{last_day.iso8601}'][aria-current='date']")
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const strip = document.querySelector('[data-day-selector]').getBoundingClientRect();
        const day = document.querySelector('[aria-current=date]').getBoundingClientRect();
        return day.left >= strip.left && day.right <= strip.right;
      })()
    JS
  end

  it "fades the confirm button behind a dashed outline while no time is chosen" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte social", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(page).to have_css("[data-summary-prompt]", text: "Escolha um horário")
    expect(computed("[data-confirm-bar]", "borderTopStyle")).to eq("dashed")
    expect(computed("[data-confirm-bar]", "borderTopWidth")).to eq("1px")
    expect(page).to fit_the_phone_width
  end

  it "drops the dashed outline once a time is chosen" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte social", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    find("[data-slot]", match: :first).click

    expect(computed("[data-confirm-bar]", "borderTopStyle")).not_to eq("dashed")
    expect(computed_hex("[data-confirm-bar]", "backgroundColor")).to eq("#F0617A")
  end

  it "enables Continuar and shows the day and time once a slot is picked" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click

    expect(page).to have_css("[data-confirm-bar]:not([disabled])", exact_text: "Continuar")
    expect(page).to have_css("[data-summary-meta]", text: "09:45", visible: :visible)
    expect(page).to have_css("[data-summary-prompt]", visible: :hidden)
  end

  it "keeps the name and phone when the booking comes back with a field error" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click
    click_button "Continuar"
    fill_in "name", with: "Ana Paula Ribeiro"
    fill_in "phone", with: "1198877"
    click_button "Confirmar 09:45"

    expect(page).to have_css("#phone_error")
    expect(page).to have_css("[name='phone'][aria-invalid='true']")
    expect(page).to have_field("name", with: "Ana Paula Ribeiro")
    expect(page).to have_field("phone", with: "(11) 9887-7")
    expect(page).to have_css("[data-slot][data-time='09:45'][aria-pressed='true']", visible: :all)
  end

  it "shows both actionable messages, focuses the name and keeps the time when confirming with no data" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte social", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    slot = find("[data-slot]", match: :first)
    slot_time = slot["data-time"]
    slot.click
    click_button "Continuar"

    click_button "Confirmar #{slot_time}"

    expect(page).to have_css("#name_error", text: "Informe seu nome.")
    expect(page.evaluate_script("document.querySelector('#name_error').getBoundingClientRect().top - document.querySelector('#name').getBoundingClientRect().bottom")).to eq(7)
    expect(page).to have_css("#phone_error", text: "Informe seu WhatsApp com DDD.")
    expect(page.evaluate_script("document.activeElement.id")).to eq("name")
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const box = document.querySelector("#name").getBoundingClientRect()
        return box.top >= 0 && box.bottom <= window.innerHeight
      })()
    JS
    expect(page).to have_css("[data-slot][data-time='#{slot_time}'][aria-pressed='true']", visible: :all)
  end

  it "focuses the WhatsApp and keeps the typed name when only the phone is wrong" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte social", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    slot = find("[data-slot]", match: :first)
    slot_time = slot["data-time"]
    slot.click
    click_button "Continuar"
    fill_in "Nome", with: "Ana Paula Ribeiro"
    fill_in "WhatsApp", with: "1198877"

    click_button "Confirmar #{slot_time}"

    expect(page.evaluate_script("document.activeElement.id")).to eq("phone")
    expect(page).to have_field("name", with: "Ana Paula Ribeiro")
    expect(page).to have_no_css("#name_error")
  end

  %w[light dark].each do |scheme|
    it "keeps the data error legible over the card in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:branding, :with_background, tenant: tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, name: "Corte social", duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      emulate_color_scheme(scheme)

      visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
      slot = find("[data-slot]", match: :first)
      slot_time = slot["data-time"]
      slot.click
      click_button "Continuar"
      click_button "Confirmar #{slot_time}"

      expect(contrast_against("#name_error", "[data-booking-data-card]")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  it "loses the race, strikes the taken slot, keeps the data and marks the nearest free" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: Time.zone.local(2026, 9, 8, 9, 0))

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click
    click_button "Continuar"
    fill_in "name", with: "Ana Paula Ribeiro"
    fill_in "phone", with: "11988771234"
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: Time.zone.local(2026, 9, 8, 9, 45))
    click_button "Confirmar 09:45"

    expect(page).to have_text("Alguém marcou 09:45 antes de você")
    expect(page).to have_css("[data-slot-taken][data-time='09:45']")
    expect(page).to have_css("[data-slot][data-time='10:30'][aria-pressed='true']")
    expect(page).to have_field("name", with: "Ana Paula Ribeiro", type: :hidden)
    expect(page).to have_css("[data-confirm-bar]", text: "Confirmar 10:30")
  end

  it "returns from Google to the chosen time, and to the nearest free one when it was taken" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    starts_at = Time.zone.local(2026, 9, 8, 11, 15)
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: starts_at)

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, starts_at: starts_at.iso8601)}"

    expect(page).to have_css("[data-slot-taken]", text: "11:15")
    expect(page).to have_css("[data-slot][data-time='10:30'][aria-pressed='true']")
    expect(page).to have_text("Esse horário acabou de ser ocupado. Escolha outro.")
    expect(page).to fit_the_phone_width
  end

  it "keeps the chosen time through a first Google sign-in and books it" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    create(:service, tenant: tenant, name: "Corte feminino", duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 3, opens_at: "09:00", closes_at: "12:00")
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2", uid: "g-1", info: { email: "ana@gmail.com", name: "Ana Paula Ribeiro" }
    )
    visit "http://#{tenant.subdomain}.zubio.com.br#{establishment_path}"
    click_on "Corte feminino"
    find("[data-day='2026-09-09']").click
    find("[data-slot][data-starts-at^='2026-09-09'][data-time='10:30']").click
    click_button "Continuar"
    click_on "Continuar com o Google"
    fill_in "phone", with: "11988771234"
    click_on "Continuar"
    find("[data-slot][data-starts-at^='2026-09-09'][data-time='10:30'][aria-pressed='true']")

    click_button "Confirmar 10:30"

    expect(page).to have_text("Comprovante enviado")
    expect(ActsAsTenant.with_tenant(tenant) { Appointment.sole.starts_at }).to eq(Time.zone.local(2026, 9, 9, 10, 30))
  end

  it "returns a known Google account to the chosen time" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2", uid: "g-1", info: { email: "ana@gmail.com", name: "Ana Paula Ribeiro" }
    )
    ActsAsTenant.with_tenant(tenant) { Client.link_google!(uid: "g-1", email: "ana@gmail.com", name: "Ana Paula Ribeiro", phone: "11988771234") }
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"
    find("[data-slot][data-time='10:30']").click
    click_button "Continuar"

    click_on "Continuar com o Google"

    expect(page).to have_no_text(Components::Client::Bookings::Panel::DATA_STEP)
    expect(page).to have_css("[data-slot][data-time='10:30'][aria-pressed='true']")
    expect(page).to have_button("Confirmar 10:30")
    expect(page).to fit_the_phone_width
  end

  it "books with the account without the data step and shows the emailed receipt" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    client = create(:client, tenant: tenant, email: "ana@gmail.com")
    sign_in_client(client)
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click

    expect(page).not_to have_content(Components::Client::Bookings::Panel::DATA_STEP)

    click_button "Confirmar 09:45"

    expect(page).to have_text("Comprovante enviado")
    expect(page).to have_text("a***@gmail.com")
    expect(page).to fit_the_phone_width
  end

  it "shows the guest receipt with the Google invite and no copy link" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:45']").click
    click_button "Continuar"
    fill_in "name", with: "Ana Paula Ribeiro"
    fill_in "phone", with: "11988771234"

    click_button "Confirmar 09:45"

    expect(page).to have_text("Não perca este horário")
    expect(page).to have_link("Continuar com o Google")
    expect(page).to have_link("Desmarcar este horário")
    expect(page).to have_no_button("Copiar link")
    expect(page).to fit_the_phone_width
  end

  %w[light dark].each do |scheme|
    it "keeps the receipt readable in #{scheme}" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 6_000)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      emulate_color_scheme(scheme)
      visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
      find("[data-slot][data-time='09:00']").click
      click_button "Continuar"
      fill_in "name", with: "Ana Paula Ribeiro"
      fill_in "phone", with: "11988771234"

      click_button "Confirmar 09:00"

      expect(page).to have_text("Horário confirmado")
      expect(contrast_ratio("[data-when]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(opaque?("[data-receipt-invite] [data-google-button]")).to be(true)
      expect(contrast_ratio("[data-receipt-invite] [data-google-button]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(opaque?("[data-receipt]")).to be(true)
      expect(contrast_against("[data-cancel-link]", "[data-receipt]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(page).to fit_the_phone_width
    end

    it "keeps the signed-in receipt readable in #{scheme}" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 6_000)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      emulate_color_scheme(scheme)
      visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
      find("[data-slot][data-time='09:00']").click

      click_button "Confirmar 09:00"

      expect(page).to have_text("Comprovante enviado")
      expect(opaque?("[data-receipt-sent] a")).to be(true)
      expect(contrast_ratio("[data-receipt-sent] a")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(page).to fit_the_phone_width
    end

    it "keeps the race screen readable in #{scheme}" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      emulate_color_scheme(scheme)
      visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
      find("[data-slot][data-time='09:45']").click
      click_button "Continuar"
      fill_in "name", with: "Ana"
      fill_in "phone", with: "11988771234"
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: Time.zone.local(2026, 9, 8, 9, 45))

      click_button "Confirmar 09:45"

      expect(contrast_ratio("[data-alert]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(page).to fit_the_phone_width
    end
  end

  it "degrades to no free slot when the race empties the day" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "09:45")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: "2026-09-08")}"
    find("[data-slot][data-time='09:00']").click
    click_button "Continuar"
    fill_in "name", with: "Ana"
    fill_in "phone", with: "11988771234"
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: Time.zone.local(2026, 9, 8, 9, 0))

    click_button "Confirmar 09:00"

    expect(page).to have_css("[data-confirm-bar][disabled]")
    expect(page).to have_text("Não sobrou nenhum horário livre neste dia.")
    expect(page).to have_link("Escolher outro dia", href: new_client_service_booking_path(service))
  end

  it "shows only the forward arrow at the start of the phone day strip" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page).to have_css("[data-day-strip-overflow-target='forward']")
    expect(page).to have_css("[data-day-strip-overflow-target='backward']", visible: :hidden)
    expect(page).to fit_the_phone_width
  end

  it "hides the forward arrow at the end of the phone day strip" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    scroll_day_strip(10000)

    expect(page).to have_css("[data-day-strip-overflow-target='backward']")
    expect(page).to have_css("[data-day-strip-overflow-target='forward']", visible: :hidden)
  end

  it "slides the strip forward on a forward-arrow tap without changing the selected day" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    tomorrow = Date.current + 1
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tomorrow.iso8601)}"

    find("[data-day-strip-overflow-target='forward']").click

    expect(page).to have_css("[data-day-strip-overflow-target='backward']")
    expect(page.evaluate_script("document.querySelector('[data-day-selector]').scrollLeft")).to be > 0
    expect(page).to have_css("[data-day='#{tomorrow.iso8601}'][aria-current='date']")
  end

  it "keeps both chevrons outside the visible window of the day strip" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"
    scroll_day_strip("strip.clientWidth")
    expect(page).to have_css("[data-day-strip-overflow-target='backward']")

    edges = page.evaluate_script(<<~JS)
      (() => {
        const strip = document.querySelector('[data-day-selector]').getBoundingClientRect();
        const forward = document.querySelector("[data-day-strip-overflow-target='forward'] svg").getBoundingClientRect();
        const backward = document.querySelector("[data-day-strip-overflow-target='backward'] svg").getBoundingClientRect();
        return { stripLeft: strip.left, stripRight: strip.right, forwardLeft: forward.left, backwardRight: backward.right };
      })()
    JS

    expect(edges["forwardLeft"]).to be >= edges["stripRight"]
    expect(edges["backwardRight"]).to be <= edges["stripLeft"]
  end

  it "shows no arrows once the day strip becomes a week grid" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    emulate_desktop_screen

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service)}"

    expect(page).to have_css("[data-day-strip-overflow-target='forward']", visible: :hidden)
    expect(page).to have_css("[data-day-strip-overflow-target='backward']", visible: :hidden)
  end

  it "keeps every field at a zoom-safe size on a phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(page).to keep_fields_zoom_safe
  end

  it "draws the data step and the confirmation like the artboard" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    find("[data-slot]", match: :first).click
    click_button "Continuar"

    expect(computed("[data-google-button]", "height")).to eq("48px")
    expect(computed("[data-google-button]", "borderRadius")).to eq("12px")
    expect(computed("[data-google-button]", "fontSize")).to eq("15px")
    expect(computed("[data-google-button]", "fontWeight")).to eq("800")
    expect(computed_hex("input[name='name']", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("input[name='phone']", "backgroundColor")).to eq("#FFFFFF")
    expect(computed("[data-booking-step='data'] [data-confirm-bar]", "height")).to eq("50px")
  end

  it "keeps what the client types readable over a dark establishment background" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")

    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(contrast_ratio("input[name='name']")).to be >= Branding::ColorScale::MIN_CONTRAST
    expect(contrast_ratio("input[name='phone']")).to be >= Branding::ColorScale::MIN_CONTRAST
  end

  it "keeps the booking whole on a 390px phone after the client types the WhatsApp" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    visit "http://#{tenant.subdomain}.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"
    find("[data-slot]", match: :first).click
    click_button "Continuar"

    fill_in "phone", with: "11988771234"

    expect(page).to have_button("Confirmar", disabled: false)
    expect(page).to fit_the_phone_width
  end

  it "paints the theme background edge to edge on a 440px phone" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F0617A")
    service = create(:service, tenant: tenant)
    emulate_phone(width: 440, height: 956)
    visit new_client_service_booking_url(service, host: "#{tenant.subdomain}.zubio.com.br")

    expect(computed_hex("body", "backgroundColor")).to eq(computed_hex("[data-page]", "backgroundColor"))
    expect(page).to fit_the_phone_width
  end
end
