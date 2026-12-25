require "rails_helper"

RSpec.describe "Owner books a new appointment", type: :system, js: true do
  it "fits a 390px phone without horizontal scroll" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: owner.professional, service: service, starts_at: Date.new(2026, 9, 8).in_time_zone.change(hour: 10)) }
    emulate_phone
    sign_in_owner(owner)

    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)

    expect(page).to fit_the_phone_width
  end

  it "finds the existing client by phone and marks today at the chosen time" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    client = create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: owner.professional, service: service, starts_at: Date.new(2026, 9, 8).in_time_zone.change(hour: 10)) }
    emulate_phone
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)

    fill_in "phone", with: "11 99123"

    expect(page).to have_content("Juliana Prado")
    expect(page).to have_content("já é cliente")
    find("[data-client-id='#{client.id}']").click

    expect(page).to have_select("service_id", selected: "Design com henna · 60 min")
    find("[data-slot][data-time='11:00']").click

    expect(page).to have_css("[data-slot-selector-target='submit']:not([disabled])", text: "Marcar hoje às 11:00")
    click_button "Marcar hoje às 11:00"

    expect(page).to have_content("11:00")
  end

  it "makes the whole matched-client row tappable, not just its checkmark" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    client = create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    emulate_phone
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)
    fill_in "phone", with: "11 99123"

    row = find("[data-client-id='#{client.id}']")

    expect(row.evaluate_script("this.getBoundingClientRect().height")).to be >= 44
  end

  it "keeps the matched client's name readable over its highlighted row in dark mode" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    emulate_phone
    emulate_color_scheme("dark")
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)

    fill_in "phone", with: "11 99123"
    foreground = Branding::ColorScale.new(computed_hex("[data-client-search-match] div > span:first-child", "color"))
    background = Branding::ColorScale.new(computed_hex("[data-client-search-match]", "backgroundColor"))

    expect(foreground.contrast_against(background)).to be >= Branding::ColorScale::MIN_CONTRAST
  end

  it "reloads the day pills for the newly selected service, not the one shown at page load" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    henna = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    manicure = create(:service, tenant: tenant, name: "Manicure", duration_minutes: 30)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 3, opens_at: "09:00", closes_at: "12:00")
    emulate_phone
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: henna.id)

    select "Manicure · 30 min", from: "service_id"
    find("[data-day='2026-09-09']").click

    expect(page).to have_css("[data-slot]", count: 6)
  end

  it "drops the chosen client when the owner types another number" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    client = create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)
    fill_in "phone", with: "11 99123"
    find("[data-client-id='#{client.id}']").click

    fill_in "phone", with: "11 90000"

    expect(page).to have_content("Novo cliente com este telefone")
    expect(page).to have_no_content("Juliana Prado")
    expect(find("input[name='client_id']", visible: :hidden).value).to eq("")
    expect(page).to have_field("name")
  end

  it "offers 'Novo cliente com este telefone' for an unknown number and asks the name" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:client, tenant: tenant, name: "Juliana Prado", phone: "11991234455")
    emulate_phone
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)

    fill_in "phone", with: "11 90000"

    expect(page).to have_content("Novo cliente com este telefone")
    expect(page).to have_field("name")
  end

  it "shows the race alert on a 390px phone when someone books the chosen slot first" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    emulate_phone
    sign_in_owner(owner)
    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)
    fill_in "phone", with: "11991234455"
    find_button("Novo cliente com este telefone")
    fill_in "name", with: "Juliana Prado"
    find("[data-slot][data-time='09:00']").click
    ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: owner.professional, service: service, starts_at: Date.new(2026, 9, 8).in_time_zone.change(hour: 9)) }

    click_button "Marcar hoje às 09:00"

    expect(page).to have_content("Alguém marcou 09:00 antes de você")
    expect(page).to have_css("[data-slot-taken][data-time='09:00']")
    expect(page).to have_css("[data-slot][data-time='10:00'][aria-pressed='true']")
    expect(page).to have_content("Juliana Prado")
    expect(page).to fit_the_phone_width
  end

  it "keeps every field at a zoom-safe size on a phone" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant, name: "Mary Sombracelhas", email: "mary@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    service = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    sign_in_owner(owner)

    visit new_owner_appointment_url(host: "#{tenant.subdomain}.zubio.com.br", service_id: service.id)

    expect(page).to keep_fields_zoom_safe
  end
end
