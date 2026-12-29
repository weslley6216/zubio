require "rails_helper"

RSpec.describe "Onboarding viewport", type: :system, js: true do
  %w[light dark].each do |scheme|
    it "fits every one of the seven screens inside a 390x800 phone, with no floating card, in #{scheme}" do
      owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
      emulate_phone(width: 390, height: 800)
      emulate_color_scheme(scheme)
      sign_in_owner(owner)
      taller_than_screen = {}
      scroll_width = {}
      without_floating_card = {}

      find_button("Começar")
      taller_than_screen["welcome"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["welcome"] = page.evaluate_script("document.documentElement.scrollWidth")
      without_floating_card["welcome"] = page.has_no_css?("[data-panel]", visible: :all)
      click_on "Começar"
      find_field("Nome da marca")
      taller_than_screen["name"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["name"] = page.evaluate_script("document.documentElement.scrollWidth")
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      find_button("Pular por enquanto")
      taller_than_screen["logo"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["logo"] = page.evaluate_script("document.documentElement.scrollWidth")
      click_on "Pular por enquanto"
      find_button("Continuar")
      taller_than_screen["colors"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["colors"] = page.evaluate_script("document.documentElement.scrollWidth")
      click_on "Continuar"
      find_button("Adicionar à lista")
      taller_than_screen["services"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["services"] = page.evaluate_script("document.documentElement.scrollWidth")
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "45"
      fill_in "Preço", with: "90,00"
      click_on "Adicionar à lista"
      click_on "Continuar com 1 serviço"
      find_button("Publicar minha página")
      taller_than_screen["working_hours"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["working_hours"] = page.evaluate_script("document.documentElement.scrollWidth")
      %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"
      click_on "Publicar minha página"
      find("body", text: "Sua página está no ar")
      taller_than_screen["final"] = page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")
      scroll_width["final"] = page.evaluate_script("document.documentElement.scrollWidth")
      without_floating_card["final"] = page.has_no_css?("[data-panel]", visible: :all)

      expect(taller_than_screen).to eq(
        "welcome" => false, "colors" => false, "name" => false, "logo" => false,
        "services" => false, "working_hours" => false, "final" => false
      )
      expect(scroll_width).to eq(
        "welcome" => 390, "colors" => 390, "name" => 390, "logo" => 390,
        "services" => 390, "working_hours" => 390, "final" => 390
      )
      expect(without_floating_card).to eq("welcome" => true, "final" => true)
    end
  end

  it "draws the final screen with the spacing of the prototype, without a logo" do
    tenant = create(:tenant)
    owner = create(:user, tenant: tenant, name: "Ana Lima")
    professional = create(:professional, tenant: tenant, user: owner)
    create(:service, tenant: tenant, duration_minutes: 30)
    ActsAsTenant.with_tenant(tenant) { professional.replace_weekly_hours!(weekdays: [ 2, 3 ], opens_at: "09:00", closes_at: "18:00") }
    emulate_phone(width: 390, height: 800)
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(page).to have_css("[data-logo-notice]")
    expect(page.evaluate_script(<<~JS)).to eq([ 14, 14 ])
      [...document.querySelectorAll("[data-summary-row]")].map((row) => row.getBoundingClientRect())
        .map((box, index, boxes) => index && Math.round(box.top - boxes[index - 1].bottom)).slice(1)
    JS
    expect(page.evaluate_script("document.documentElement.scrollHeight")).to eq(800)
  end

  it "gives every Editar of the final screen a 44px touch target" do
    tenant = create(:tenant)
    owner = create(:user, tenant: tenant, name: "Ana Lima")
    professional = create(:professional, tenant: tenant, user: owner)
    create(:service, tenant: tenant, duration_minutes: 30)
    ActsAsTenant.with_tenant(tenant) { professional.replace_weekly_hours!(weekdays: [ 2, 3 ], opens_at: "09:00", closes_at: "18:00") }
    sign_in_owner(owner)

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(page).to have_link("Editar", count: 3)
    expect(page.evaluate_script(<<~JS)).to eq([ true, true, true ])
      [...document.querySelectorAll("[data-summary-row] a")].map((link) => {
        const box = link.getBoundingClientRect();
        const middle = box.top + box.height / 2;
        return [-21, 21].every((offset) => document.elementFromPoint(box.left + box.width / 2, middle + offset) === link);
      })
    JS
  end

  [ 360, 390 ].each do |width|
    it "keeps each share action on one line, on the final screen and on the panel, at #{width}px" do
      tenant = create(:tenant)
      sign_in_owner(create(:user, :with_professional, tenant: tenant))
      emulate_phone(width: width, height: 800)

      visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"
      find("[data-share-open]")
      final_lines = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[data-share-actions] > *")].map((action) => {
          const range = document.createRange();
          range.selectNodeContents(action.lastChild.lastChild || action.lastChild);
          return range.getClientRects().length;
        })
      JS

      visit "http://#{tenant.subdomain}.zubio.com.br#{owner_panel_path}"
      find("[data-share-panel-mobile]")
      panel_lines = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("[data-share-panel-mobile] a, [data-share-panel-mobile] button")].map((action) => {
          const range = document.createRange();
          range.selectNodeContents(action.lastChild.lastChild || action.lastChild);
          return range.getClientRects().length;
        })
      JS

      expect(final_lines + panel_lines).to eq([ 1, 1, 1, 1 ])
      expect(page).to fit_the_phone_width
    end
  end

  it "keeps every onboarding field at a zoom-safe size on a phone" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)

    expect(page).to keep_fields_zoom_safe
  end

  it "hides the desktop top bar on a phone" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    emulate_phone(width: 390, height: 800)
    sign_in_owner(owner)
    click_on "Começar"

    expect(page).to have_no_css("a", text: "Salvar e continuar depois", visible: :visible)

    emulate_desktop_screen(width: 1440, height: 900)

    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
  end

  it "keeps the 14px rhythm between the blocks of services and working hours on a phone" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_phone(width: 390, height: 844)
    gaps = <<~JS
      (() => {
        const heading = [...document.querySelectorAll("h1")].find((element) => element.offsetParent !== null)
        const blocks = [...heading.parentElement.children].filter((element) => element.offsetHeight > 0).map((element) => element.getBoundingClientRect())
        return blocks.slice(1).map((block, index) => Math.round(block.top - blocks[index].bottom))
      })()
    JS
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    click_on "Adicionar à lista"
    find("[data-service-row]")

    services = page.evaluate_script(gaps)
    click_on "Continuar com 1 serviço"
    find("[data-weekday-chips]")
    working_hours = page.evaluate_script(gaps)

    expect(services).to eq([ 8, 14, 14 ])
    expect(working_hours).to eq([ 8, 14, 14, 10, 14 ])
  end
end
