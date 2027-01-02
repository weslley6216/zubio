require "rails_helper"

RSpec.describe "Owner working hours", type: :system, js: true do
  %w[light dark].each do |scheme|
    it "renders an open day with its name and a legible toggle, in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      emulate_color_scheme(scheme)
      sign_in_owner(owner)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      expect(page).to have_css("[data-day='2'] input[name='working_hours[2][active]'][checked]", visible: :all)
      expect(page).to have_text("Terça")
      expect(contrast_against("[data-day='2'] span", "[data-day='2']")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(page).to fit_the_phone_width
    end
  end

  it "reveals the break fields on + Intervalo and drops them on −" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(3 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)
    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    find("[data-day='3'] [data-add-break]").click

    expect(page).to have_field("working_hours[3][break_starts_at]", visible: :visible)

    within("[data-day='3']") { find("button[aria-label='Tirar o intervalo']").click }
    find("[data-day='3'] [name='working_hours[3][closes_at]']")
    click_button Views::Owner::WorkingHours::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::WorkingHoursController::SAVED)
    expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.count }).to eq(1)
  end

  it "copies the expediente and break to the open days and leaves the closed ones shut" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) do
      professional.replace_working_hours!(2 => [ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ], 3 => [ [ "10:00", "16:00" ] ])
    end
    sign_in_owner(owner)
    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    find("[data-day='2'] [data-copy]").click
    click_button Views::Owner::WorkingHours::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::WorkingHoursController::SAVED)
    wednesday = ActsAsTenant.with_tenant(tenant) { professional.working_hours.for_weekday(3).ordered.to_a }.map { |working_hour| [ working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] }
    expect(wednesday).to eq([ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ])
    expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.for_weekday(0).count }).to eq(0)
  end

  it "reopens a grouped closed day through the details and saves its hours" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)
    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    find("[data-closed-days] summary").click
    find("[data-day='0'] label").click
    click_button Views::Owner::WorkingHours::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::WorkingHoursController::SAVED)
    expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.for_weekday(0).count }).to eq(1)
  end

  it "keeps the day controls tall enough to tap on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ], 3 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    expect(page).to have_css("[data-day='3'] [data-add-break]", visible: :visible)
    expect(page.evaluate_script("document.querySelector(\"[data-day='3'] [data-add-break]\").getBoundingClientRect().height")).to be >= 40
    expect(page.evaluate_script("document.querySelector(\"[data-day='2'] button[aria-label='Tirar o intervalo']\").getBoundingClientRect().height")).to be >= 44
    expect(page.evaluate_script("document.querySelector(\"[data-day='2'] label\").getBoundingClientRect().height")).to be >= 26
    expect(page).to fit_the_phone_width
  end

  it "keeps the time fields at a zoom-safe size on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    expect(page).to keep_fields_zoom_safe
  end

  it "keeps the closed days grouped on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    expect(page).to have_css("[data-closed-days] summary", visible: :visible)
    expect(page).to have_css("[data-closed-label]", visible: :hidden)
    expect(page).to have_css("[data-schedule-tabs='inline']", visible: :hidden)
    expect(page).to have_css("[data-schedule-tabs='bar']", visible: :visible)
    expect(page).to fit_the_phone_width
  end

  it "reaches the preview from the schedule bar on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, :with_professional, tenant: tenant)
    create(:service, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
    emulate_phone
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    expect(page).to have_css("[data-schedule-tabs='bar']", visible: :visible)
    expect(page).to have_css("[data-schedule-tabs='inline']", visible: :hidden)
    expect(page).to fit_the_phone_width

    within("[data-schedule-tabs='bar']") { click_link Components::Owner::ScheduleTabs::PREVIEW_LABEL }

    expect(page).to have_current_path(owner_availability_path)
    expect(page).to have_css("[data-slot]")
  end

  it "spaces the heading, the week and the footer like the phone prancheta" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    gaps = page.evaluate_script(<<~JS)
      [ [ "h1", "h1 + p" ], [ "h1 + p", "[data-closed-days]" ], [ "[data-day='2']", "input[type=submit]" ], [ "input[type=submit]", "input[type=submit] + p" ] ]
        .map((pair) => pair.map((selector) => document.querySelector(`main ${selector}`).getBoundingClientRect()))
        .map(([ above, below ]) => Math.round(below.top - above.bottom))
    JS
    expect(gaps).to eq([ 4, 14, 14, 14 ])
  end

  it "moves from the expediente to the catalog through the section bar" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant)
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_phone
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
    within("[data-section-tabs]") { click_link "Serviços" }

    expect(page).to have_current_path(owner_services_path)
  end

  it "sets the outside-hours warning 14px from the subtitle and from the week on the phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant)
    professional = create(:professional, tenant: tenant, user: owner)
    tuesday = Date.current.next_week(:tuesday)
    ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
    create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant), starts_at: tuesday.in_time_zone.change(hour: 10))
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday)
    sign_in_owner(owner)

    visit "http://estudio-aurora.zubio.com.br#{edit_owner_working_hours_path}"

    expect(page).to have_css("[data-outside-hours]")
    expect(page).to fit_the_phone_width
    expect(page.evaluate_script(<<~JS)).to eq([ 14, 14 ])
      (() => {
        const box = (selector) => document.querySelector(selector).getBoundingClientRect();
        const warning = box("[data-outside-hours]");
        return [ warning.top - box("main h1 + p").bottom, box("main form[data-controller~='working-week']").top - warning.bottom ].map(Math.round);
      })()
    JS
  end

  it "starts the title 20px under the schedule bar on the phone" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    owner = create(:user, :with_professional, tenant: tenant)
    emulate_phone
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

    bar = page.evaluate_script("document.querySelector(\"[data-schedule-tabs='bar']\").getBoundingClientRect().toJSON()")
    title = page.evaluate_script("document.querySelector('main h1').getBoundingClientRect().toJSON()")
    expect(title["top"] - bar["bottom"]).to be_within(0.5).of(20)
  end

  describe "desktop layout" do
    it "keeps the section bar off the desktop, the band leads instead" do
      tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
      owner = create(:user, :with_professional, tenant: tenant)
      emulate_desktop_screen(width: 1280)
      sign_in_owner(owner)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      expect(page).to have_css("[data-owner-band] [aria-current='page']", text: "Horários", visible: :visible)
      expect(page).to have_css("[data-section-tabs]", visible: :hidden)
    end

    it "walks the days in week order with the keyboard, even with a closed day midweek" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ], 4 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)
      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      page.execute_script("document.querySelector(\"[data-schedule-tabs='inline'] a:last-child\").focus()")
      focused_days = 25.times.map do
        page.driver.browser.keyboard.type(:tab)
        page.evaluate_script("document.activeElement.closest('[data-day]')?.dataset.day")
      end

      expect(focused_days.compact.chunk_while { |previous, current| previous == current }.map(&:first)).to eq(%w[0 1 2 3 4 5 6])
    end

    it "returns the closed days to their group when the window shrinks to a phone" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ], 4 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)
      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
      expect(page).to have_no_css("[data-closed-days] [data-day]", visible: :all)

      emulate_phone

      expect(page).to have_css("[data-closed-days] [data-day]", count: 5, visible: :all)
      expect(page).to have_css("[data-closed-days] summary", visible: :visible)
      expect(page).to fit_the_phone_width
    end

    it "rings only the toggle that holds the keyboard focus" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)
      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      page.execute_script("document.querySelector(\"[data-schedule-tabs='inline'] a:last-child\").focus()")
      page.driver.browser.keyboard.type(:tab)

      expect(page.evaluate_script("document.activeElement.id")).to eq("working_hours_active_0")
      expect(computed("[data-day='0'] label", "outlineStyle")).to eq("solid")
      expect(computed("[data-day='2'] label", "outlineStyle")).to eq("none")
    end

    it "lays the expediente and the break side by side on the desktop" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      opens_top = page.evaluate_script("document.querySelector(\"[data-day='2'] [data-field='opens_at']\").getBoundingClientRect().top")
      break_top = page.evaluate_script("document.querySelector(\"[data-day='2'] [data-field='break_starts_at']\").getBoundingClientRect().top")
      expect(opens_top).to eq(break_top)
    end

    it "offers + Intervalo beside the expediente on the desktop" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      opens_center = page.evaluate_script(<<~JS)
        (({ top, height }) => top + height / 2)(document.querySelector("[data-day='5'] [data-field='opens_at']").getBoundingClientRect())
      JS
      add_break_center = page.evaluate_script(<<~JS)
        (({ top, height }) => top + height / 2)(document.querySelector("[data-day='5'] [data-add-break]").getBoundingClientRect())
      JS
      expect(add_break_center).to be_within(1).of(opens_center)
    end

    it "gives each closed day its own row in week order on the desktop" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) do
        professional.replace_working_hours!(1 => [ [ "09:00", "18:00" ] ], 2 => [ [ "09:00", "18:00" ] ], 4 => [ [ "09:00", "18:00" ] ], 5 => [ [ "09:00", "18:00" ] ], 6 => [ [ "09:00", "18:00" ] ])
      end
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"

      tops = (0..6).map { |weekday| page.evaluate_script("document.querySelector(\"[data-day='#{weekday}']\").getBoundingClientRect().top") }
      expect(tops).to eq(tops.sort)
      expect(page.evaluate_script("getComputedStyle(document.querySelector(\"[data-day='0'] [data-closed-label]\")).display")).not_to eq("none")
      expect(page.evaluate_script("getComputedStyle(document.querySelector(\"[data-day='3'] [data-closed-label]\")).display")).not_to eq("none")
      expect(page).to have_css("[data-closed-days] summary", visible: :hidden)
    end

    it "hides the break on − on the desktop" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(3 => [ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
      within("[data-day='3']") { find("button[aria-label='Tirar o intervalo']").click }

      expect(page).to have_css("[data-day='3'] [data-break]", visible: :hidden)
      expect(page).to have_css("[data-day='3'] [data-add-break]", visible: :visible)
    end

    it "tints the refused row and saves nothing" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ], 4 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
      within("[data-day='4']") do
        find("[data-add-break]").click
        fill_in "Início do intervalo", with: "17:30"
        fill_in "Fim do intervalo", with: "18:30"
      end
      click_button Views::Owner::WorkingHours::Edit::SUBMIT_LABEL

      expect(page).to have_text(Owner::WorkingHoursController::REFUSED)
      expect(computed_hex("[data-day='4']", "backgroundColor")).to eq("#FEF3F2")
      expect(computed_hex("[data-day='2']", "backgroundColor")).not_to eq("#FEF3F2")
      expect(computed_hex("[data-day='4'] [data-field='opens_at']", "backgroundColor")).to eq("#FFFFFF")
      saved_hours = ActsAsTenant.with_tenant(tenant) { professional.working_hours.for_weekday(4).ordered.to_a }
      expect(saved_hours.map { |working_hour| [ working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] }).to eq([ [ "09:00", "18:00" ] ])
    end

    it "focuses the first day the server refused in the week form" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ], 4 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
      within("[data-day='4']") do
        find("[data-add-break]").click
        fill_in "Início do intervalo", with: "17:30"
        fill_in "Fim do intervalo", with: "18:30"
      end
      click_button Views::Owner::WorkingHours::Edit::SUBMIT_LABEL

      expect(page).to have_css("[data-day='4'] [aria-invalid='true']:focus")
    end

    it "reaches the days off through the tab" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, :with_professional, tenant: tenant)
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1280)

      visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_working_hours_path}"
      within("[data-schedule-tabs='inline']") { click_link Components::Owner::ScheduleTabs::EXCEPTIONS_LABEL }

      expect(page).to have_current_path(owner_schedule_exceptions_path)
    end
  end
end
