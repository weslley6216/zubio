require "rails_helper"

RSpec.describe "Owner schedule exceptions", type: :system, js: true do
  it "fits the exceptions screen on the phone screen" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to fit_the_phone_width
  end

  it "lays the form to the left and the upcoming list to the right on the 1280px desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday, reason: "Feriado")
    create(:schedule_exception, :with_alternate_hours, tenant: tenant, professional: professional, occurs_on: tuesday + 1)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1280, height: 900)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-schedule-tabs='inline']", visible: :visible)
    expect(page).to have_css("[data-schedule-tabs='bar']", visible: :hidden)
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const box = (selector) => document.querySelector(selector).getBoundingClientRect();
        const form = box("main form[action='#{owner_schedule_exceptions_path}']");
        const list = box("[data-exceptions]");
        return form.right <= list.left + 0.5 && form.top < list.bottom && list.top < form.bottom;
      })()
    JS
  end

  it "sets the outside-hours warning above the upcoming list in the right column on the desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday, reason: "Feriado")
    create(:schedule_exception, :with_alternate_hours, tenant: tenant, professional: professional, occurs_on: tuesday + 1)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1280, height: 900)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const box = (selector) => document.querySelector(selector).getBoundingClientRect();
        const form = box("main form[action='#{owner_schedule_exceptions_path}']");
        const list = box("[data-exceptions]");
        const warning = box("[data-outside-hours]");
        return warning.bottom <= list.top + 0.5 && warning.left >= form.right - 0.5;
      })()
    JS
  end

  it "stacks the form, the list and the warning on the phone with the warning last and no sideways scroll" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday, reason: "Feriado")
    create(:schedule_exception, :with_alternate_hours, tenant: tenant, professional: professional, occurs_on: tuesday + 1)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-schedule-tabs='bar']", visible: :visible)
    expect(page).to have_css("[data-schedule-tabs='inline']", visible: :hidden)
    expect(page).to fit_the_phone_width
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const box = (selector) => document.querySelector(selector).getBoundingClientRect();
        const form = box("main form[action='#{owner_schedule_exceptions_path}']");
        const list = box("[data-exceptions]");
        const warning = box("[data-outside-hours]");
        return form.bottom <= list.top + 0.5 && list.bottom <= warning.top + 0.5;
      })()
    JS
  end

  it "draws the badge small and uppercase on the phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:schedule_exception, tenant: tenant, professional: create(:professional, tenant: tenant, user: owner))
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-exception]")
    expect(computed("[data-badge]", "fontSize")).to eq("10px")
    expect(computed("[data-badge]", "textTransform")).to eq("uppercase")
  end

  it "draws the badge in sentence case on the desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:schedule_exception, tenant: tenant, professional: create(:professional, tenant: tenant, user: owner))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1280, height: 900)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-exception]")
    expect(computed("[data-badge]", "fontSize")).to eq("11px")
    expect(computed("[data-badge]", "textTransform")).to eq("none")
  end
end
