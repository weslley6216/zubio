require "rails_helper"

RSpec.describe "Owner previews the day's availability", type: :system, js: true do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Mary Sombracelhas") }
  let(:owner) { create(:user, :with_professional, tenant: tenant, email: "mary@example.com", password: "s3cr3t123") }

  it "fits a 390px phone without horizontal scroll" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    create(:branding, tenant: tenant)
    create(:service, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    emulate_phone
    sign_in_owner(owner)

    visit owner_availability_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(page).to have_css("[data-slot]")
    expect(page).to fit_the_phone_width
  end

  it "paints a tapped closed day as chosen and says it is closed" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    create(:branding, tenant: tenant)
    create(:service, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    create(:schedule_exception, tenant: tenant, professional: owner.professional, occurs_on: Date.new(2026, 9, 9))
    emulate_phone
    sign_in_owner(owner)
    visit owner_availability_url(host: "#{tenant.subdomain}.zubio.com.br")
    chosen_look = find("a[data-day='2026-09-08']")[:class].split.sort

    find("a[data-day='2026-09-09']").click

    expect(page).to have_content(I18n.t("owner.availabilities.closed_day"))
    expect(find("a[data-day='2026-09-09'][aria-current='date']")[:class].split.sort).to eq(chosen_look)
  end

  it "gives a closed day its closed look back once another day is chosen" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    create(:branding, tenant: tenant)
    create(:service, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    emulate_phone
    sign_in_owner(owner)
    visit owner_availability_url(host: "#{tenant.subdomain}.zubio.com.br", day: "2026-09-09")
    closed_look = find("a[data-day='2026-09-10']")[:class].split.sort

    find("a[data-day='2026-09-08']").click

    expect(page).to have_css("[data-slot]")
    expect(find("a[data-day='2026-09-09']:not([aria-current])")[:class].split.sort).to eq(closed_look)
  end

  it "swaps the grid when another service is chosen" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    create(:branding, tenant: tenant)
    create(:service, tenant: tenant, name: "Design", duration_minutes: 45)
    create(:service, tenant: tenant, name: "Retoque", duration_minutes: 30)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "10:30")
    emulate_phone
    sign_in_owner(owner)
    visit owner_availability_url(host: "#{tenant.subdomain}.zubio.com.br")

    select "Retoque · 30 min", from: "service_id"

    expect(page).to have_css("[data-slot][data-time='09:30']")
  end
end
