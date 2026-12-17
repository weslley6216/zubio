require "rails_helper"

RSpec.describe "Onboarding accent", type: :system, js: true do
  it "paints the services question in the chosen accent over the neutrals" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    page.execute_script("document.getElementById('service_name').focus()")

    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#addService']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#addService']", "color")).to eq("#0E1A24")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "color")).to eq("#0E1A24")
    expect(computed_hex("div:has(> [data-onboarding-target='cardLabel'])", "borderTopColor")).to eq("#F0617A")
    expect(computed_hex("div:has(> [data-onboarding-target='cardLabel'])", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("main", "backgroundColor")).to eq("#F4F6F8")
    expect(computed_hex("#service_name", "outlineColor")).to eq("#F0617A")
    expect(page).to fit_the_phone_width
  end

  it "repaints the services question when the owner goes back and changes the accent" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    page.driver.clear_network_traffic

    find("[data-onboarding-target='back']").click
    find("[data-onboarding-target='back']").click
    find("[data-onboarding-target='back']").click
    find("[data-swatch-row] [data-swatch='#F2B33D']").click
    click_on "Continuar"
    click_on "Continuar"
    click_on "Pular por enquanto"

    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#addService']", "backgroundColor")).to eq("#F2B33D")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#F2B33D")
    expect(page.driver.network_traffic.count { |exchange| exchange.request&.type?("document") }).to eq(0)
  end

  it "keeps the typed accent across a reload" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    within(%(fieldset[aria-label="Destaque"])) do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    fill_in "branding[brand_600_custom]", with: "#4A90D9"
    find("[data-controller='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    page.refresh

    expect(page).to have_css("[data-onboarding-section='services']:not([hidden])")
    expect(computed_hex("button[data-action='onboarding#addService']", "backgroundColor")).to eq("#4A90D9")
    expect(computed_hex("div:has(> [data-onboarding-target='cardLabel'])", "borderTopColor")).to eq("#4A90D9")
  end

  it "keeps the dark neutrals and the accent on a dark phone" do
    emulate_color_scheme("dark")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    expect(computed_hex("main", "backgroundColor")).to eq("#0B1117")
    expect(computed_hex("button[data-action='onboarding#addService']", "backgroundColor")).to eq("#F0617A")
  end

  it "marks the chosen weekday in the dark tone of the accent on a dark phone" do
    emulate_color_scheme("dark")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    find("label", text: "Ter", exact_text: true).click

    expect(computed_hex("[data-onboarding-section='working_hours'] label:has(input:checked) span", "backgroundColor")).to eq("#660A1A")
    expect(computed_hex("[data-onboarding-section='working_hours'] label:has(input:checked) span", "borderTopColor")).to eq("#F0617A")
  end

  it "outlines the service being edited in the accent" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"

    click_on "Editar"

    expect(computed_hex("[data-service-row][data-editing]", "borderTopColor")).to eq("#F0617A")
  end

  it "leaves no platform color from the name to the working hours" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    platform = Branding::ColorScale.new(Branding::DEFAULT_BRAND_600).tokens.values
      .map { |hex| "rgb(#{hex.delete('#').scan(/../).map { |channel| channel.to_i(16) }.join(', ')})" }
    script = <<~JS
      [...document.querySelectorAll("section:not([hidden]) *")]
        .filter((node) => node.getClientRects().length > 0)
        .filter((node) => { const style = getComputedStyle(node)
          return [style.backgroundColor, style.borderTopColor, style.color].some((color) => #{platform.to_json}.includes(color)) })
        .map((node) => node.className)
    JS
    readings = { welcome: page.evaluate_script(script) }
    click_on "Começar"
    find("[data-swatch-row] [data-swatch='#F2B33D']").click
    click_on "Continuar"
    readings[:name] = page.evaluate_script(script)
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    readings[:logo] = page.evaluate_script(script)
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    readings[:services] = page.evaluate_script(script)
    click_on "Continuar com 1 serviço"
    find("label", text: "Ter", exact_text: true).click
    readings[:working_hours] = page.evaluate_script(script)

    expect(readings.except(:welcome).values).to all(eq([]))
    expect(readings.fetch(:welcome)).not_to eq([])
  end

  it "closes on the saved accent" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, brand_background: "#16324A", brand_600: "#F0617A")
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(computed_hex("main > div:first-child", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("main a[href='#{owner_appointments_path}']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("main", "backgroundColor")).to eq("#F4F6F8")
    expect(page).to fit_the_phone_width
  end

  it "opens the agenda on neutrals, not on the chosen background" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, brand_background: "#16324A", brand_600: "#F0617A")
    canvas = Branding::PanelPalette.new(Branding::ColorScale.new("#F0617A")).neutrals(:light).fetch("canvas").upcase
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("html", "backgroundColor")).to eq(canvas)
    expect(computed_hex("html", "backgroundColor")).not_to eq("#16324A")
  end
end
