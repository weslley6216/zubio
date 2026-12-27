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

  it "fills the outside-hours warning with the danger-soft box from the prancheta" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(opaque?("[data-outside-hours]")).to be(true)
    expect(computed_hex("[data-outside-hours]", "backgroundColor")).to eq("#FEF3F2")
    expect(computed_hex("[data-outside-hours]", "borderTopColor")).to eq("#F4BFB8")
    expect(computed("[data-outside-hours-heading]", "lineHeight")).to eq("normal")
  end

  %w[light dark].each do |scheme|
    it "keeps the warning heading and body legible on the #{scheme} theme" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      tuesday = Date.current.next_week(:tuesday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday)
      sign_in_owner(owner)
      emulate_color_scheme(scheme)

      visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

      expect(contrast_against("[data-outside-hours-heading]", "[data-outside-hours]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(contrast_against("[data-outside-hours-body]", "[data-outside-hours]")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  it "wraps a long client name in the warning without a sideways scroll on the phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant),
      client: create(:client, tenant: tenant, name: "Maria Aparecida de Souza Albuquerque Nascimento"), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-outside-hours]")
    expect(page).to fit_the_phone_width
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

  it "draws the form controls with the phone prancheta measures" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_field("Data")
    expect(%w[height borderRadius fontWeight].map { |property| computed("#schedule_exception_occurs_on", property) }).to eq(%w[46px 8px 700])
    expect(%w[height borderRadius fontSize fontWeight].map { |property| computed("main form [type=submit]", property) }).to eq(%w[48px 10px 15px 800])
  end

  it "draws the form controls with the desktop prancheta measures" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1280, height: 900)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_field("Data")
    expect(%w[height borderRadius fontWeight].map { |property| computed("#schedule_exception_occurs_on", property) }).to eq(%w[46px 10px 700])
    expect(%w[height borderRadius fontSize fontWeight].map { |property| computed("main form [type=submit]", property) }).to eq(%w[44px 10px 14px 700])
  end

  it "finishes the empty card like the form card beside it on the desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1280, height: 900)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-empty]")
    expect(computed("[data-empty]", "borderRadius")).to eq("16px")
    expect(computed("[data-empty]", "boxShadow")).to eq(computed("main form", "boxShadow"))
  end

  it "keeps the phone tab bar against the header, above the saved message" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)
    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"
    page.execute_script("document.querySelector('#schedule_exception_occurs_on').value = '#{Date.current.next_week(:monday).iso8601}'")

    click_on "Registrar"

    expect(page).to have_text("Folga registrada.")
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const bar = document.querySelector("[data-schedule-tabs='bar']").getBoundingClientRect();
        const message = [...document.querySelectorAll("[role='status'], [role='alert']")].find((node) => node.textContent.includes("Folga registrada.")).getBoundingClientRect();
        return bar.bottom <= message.top + 0.5;
      })()
    JS
  end

  it "opens the week from a tap just above the phone pill, inside its 44px target" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    expect(page).to have_css("[data-schedule-tabs='bar']", visible: :visible)
    expect(page.evaluate_script(<<~JS)).to eq([ "Minha semana", "Minha semana" ])
      (() => {
        const pill = document.querySelector("[data-schedule-tabs='bar'] a").getBoundingClientRect();
        const middle = pill.left + pill.width / 2;
        return [pill.top - 5, pill.bottom + 5].map((height) => document.elementFromPoint(middle, height).textContent);
      })()
    JS
  end

  it "focuses the date the server refused" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)
    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"

    click_button "Registrar"

    expect(page).to have_css("#schedule_exception_occurs_on:focus[aria-invalid='true'][aria-describedby='schedule_exception_occurs_on_error']")
    expect(page).to have_css("#schedule_exception_occurs_on_error", text: "informe a data")
    expect(page).to fit_the_phone_width
  end

  it "focuses the opening time when the attended day comes back without a window" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    create(:professional, tenant: tenant, user: owner)
    sign_in_owner(owner)
    visit "http://estudio-aurora.zubio.com.br#{owner_schedule_exceptions_path}"
    fill_in "Data", with: Date.current.next_week(:saturday)
    find("#schedule_exception_attends", visible: :all).ancestor("label").click

    click_button "Registrar"

    expect(page).to have_css("[name='schedule_exception[opens_at]']:focus[aria-invalid='true'][aria-describedby='schedule_exception_window_error']")
    expect(page).to have_css("[name='schedule_exception[closes_at]'][aria-invalid='true']")
    expect(page).to have_css("#schedule_exception_window_error")
  end
end
