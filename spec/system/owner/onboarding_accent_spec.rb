require "rails_helper"

RSpec.describe "Onboarding accent", type: :system, js: true do
  it "paints the services question in the chosen accent over the neutrals" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    page.execute_script("document.getElementById('service_name').focus()")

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
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    page.driver.clear_network_traffic

    find("[data-onboarding-target='back']").click
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#F2B33D']").click
    click_on "Continuar"

    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#F2B33D")
    expect(page.driver.network_traffic.count { |exchange| exchange.request&.type?("document") }).to eq(0)
  end

  it "keeps the typed accent across a reload" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    within(%(fieldset[aria-label="Destaque"])) do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    fill_in "branding[accent_hex_custom]", with: "#4A90D9"
    find("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
    click_on "Continuar"

    page.refresh

    expect(page).to have_css("[data-onboarding-section='services']:not([hidden])")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#4A90D9")
    expect(computed_hex("div:has(> [data-onboarding-target='cardLabel'])", "borderTopColor")).to eq("#4A90D9")
  end

  it "keeps the dark neutrals and the accent on a dark phone" do
    emulate_color_scheme("dark")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    expect(computed_hex("main", "backgroundColor")).to eq("#0B1117")
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#F0617A")
  end

  it "marks the chosen weekday in the dark tone of the accent on a dark phone" do
    emulate_color_scheme("dark")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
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
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"

    click_on "Editar"

    expect(computed_hex("[data-service-row][data-editing]", "borderTopColor")).to eq("#F0617A")
  end

  it "wears no brand color on the name and the logo, asked before any color is chosen" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("h1", text: "Tem uma logo?")
    starting = Branding::ColorScale.new(Branding::Palette::STARTING.fetch(:accent_hex)).tokens.values

    painted = %w[name logo colors].index_with do |section|
      page.evaluate_script(<<~JS)
        (() => {
          const hex = (color) => "#" + (color.match(/\\d+/g) || []).slice(0, 3).map((channel) => Number(channel).toString(16).padStart(2, "0")).join("")
          return [...document.querySelectorAll("[data-onboarding-section='#{section}'] *")].filter((element) => {
            const style = getComputedStyle(element)
            return [style.backgroundColor, style.borderTopColor, style.color].some((color) => #{starting.map(&:downcase).to_json}.includes(hex(color)))
          }).length
        })()
      JS
    end

    expect(painted.slice("name", "logo")).to eq("name" => 0, "logo" => 0)
    expect(painted["colors"]).to be_positive
  end

  it "leaves no platform color from the services to the working hours" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    platform = Branding::ColorScale.new(Branding::DEFAULT_ACCENT).tokens.values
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
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    readings[:services] = page.evaluate_script(script)
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label", text: "Ter", exact_text: true).click
    readings[:working_hours] = page.evaluate_script(script)

    expect(readings.except(:welcome).values).to all(eq([]))
    expect(readings.fetch(:welcome)).not_to eq([])
  end

  it "dresses the add-service button in the accent's soft pair, with Continuar as the only full color" do
    emulate_color_scheme("light")
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    add_button = "button[data-action='onboarding#addService']"
    continue_button = "[data-onboarding-section='services'] button[data-action='onboarding#next']"
    expect(computed_hex(add_button, "backgroundColor")).to eq("#FEF1F3")
    expect(computed_hex(add_button, "borderTopColor")).to eq("#F0617A")
    expect(computed_hex(add_button, "color")).to eq("#C41332")
    expect(computed_hex(continue_button, "backgroundColor")).to eq("#F0617A")
    expect(computed_hex(add_button, "backgroundColor")).not_to eq(computed_hex(continue_button, "backgroundColor"))
  end

  it "keeps the edit commit button in the same accent soft pair" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"

    click_on "Editar"

    commit = "button[data-action='onboarding#addService']"
    expect(page).to have_css("#{commit} [data-onboarding-target='commitLabel']", text: "Salvar alterações")
    expect(computed_hex(commit, "backgroundColor")).to eq("#FEF1F3")
    expect(computed_hex(commit, "borderTopColor")).to eq("#F0617A")
    expect(computed_hex(commit, "color")).to eq("#C41332")
  end

  it "closes on the saved accent" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F0617A")
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(computed_hex("main > div:first-child", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("main [data-share-open]", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("main", "backgroundColor")).to eq("#F4F6F8")
    expect(page).to fit_the_phone_width
  end

  it "opens the agenda on neutrals, not on the chosen background" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F0617A")
    canvas = Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:light).fetch("canvas").upcase
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("html", "backgroundColor")).to eq(canvas)
    expect(computed_hex("html", "backgroundColor")).not_to eq("#16324A")
  end

  it "keeps the Zubio emblem in the platform color on the welcome" do
    emulate_color_scheme("light")

    sign_in_owner(create(:user, :with_professional, tenant: create(:tenant, :onboarding)))

    expect(computed_hex("[data-onboarding-section='welcome'] > div:first-child > span", "backgroundColor")).to eq("#4F46E5")
  end

  it "writes the services question in the onboarding greys" do
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: create(:tenant, :onboarding)))

    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    expect(computed_hex("[data-onboarding-section='services'] h1 + p", "color")).to eq("#5D6E7F")
    expect(computed_hex("[data-onboarding-target='cardLabel']", "color")).to eq("#75899A")
    expect(computed_hex("button[data-action='onboarding#addService'] + p", "color")).to eq("#5D6E7F")
  end

  it "writes the working hours question in the onboarding greys" do
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: create(:tenant, :onboarding)))
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    click_on "Adicionar à lista"

    click_on "Continuar com 1 serviço"

    expect(computed_hex("[data-onboarding-section='working_hours'] label span", "color")).to eq("#5D6E7F")
    expect(computed_hex("[data-onboarding-section='working_hours'] label span", "borderTopColor")).to eq("#CFD9E1")
    expect(computed_hex("button[data-action='onboarding#applyShortcut']", "color")).to eq("#0E1A24")
    expect(computed_hex("[data-schedule-card] > span", "color")).to eq("#75899A")
    expect(computed_hex("[data-schedule-card] > div > span", "color")).to eq("#0E1A24")
  end

  it "writes the final page in the onboarding greys" do
    tenant = create(:tenant)
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(computed_hex("main [data-configured-label]", "color")).to eq("#75899A")
    expect(computed_hex("main [data-logo-notice]", "color")).to eq("#5D6E7F")
    expect(page.evaluate_script("getComputedStyle(document.querySelector('main h1 + p')).opacity")).to eq("1")
  end

  it "writes the final page in the dark onboarding greys on a dark phone" do
    tenant = create(:tenant)
    emulate_color_scheme("dark")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"

    expect(computed_hex("main [data-configured-label]", "color")).to eq("#8EA1B0")
    expect(computed_hex("main [data-logo-notice]", "color")).to eq("#9BAEBC")
  end

  it "keeps the panel greys outside the onboarding" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F0617A")
    muted = Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:light).fetch("ink-muted").upcase
    emulate_color_scheme("light")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_brand_name_path}"

    expect(computed_hex("h1 + p", "color")).to eq(muted)
  end
end
