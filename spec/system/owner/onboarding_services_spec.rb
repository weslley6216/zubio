require "rails_helper"

RSpec.describe "Onboarding services", type: :system, js: true do
  it "lists each typed duration with its human label" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    [ [ "Corte", "25" ], [ "Barba", "40" ], [ "Sobrancelha", "50" ], [ "Spa", "75" ] ].each do |name, duration|
      fill_in "Nome", with: name
      fill_in "Duração", with: duration
      click_on "Adicionar à lista"
    end

    expect(all("[data-service-meta]").map { |node| node.text.split(" · ").first }).to eq(
      [ "25 min", "40 min", "50 min", "1 h 15 min" ]
    )
  end

  it "opens the numeric keypad and keeps the min suffix in view" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    expect(find_field("Duração")[:inputmode]).to eq("numeric")
    expect(page).to have_css("span", text: "min", exact_text: true)

    fill_in "Duração", with: "40"

    expect(page).to have_css("span", text: "min", exact_text: true)
  end

  it "refuses a service with no duration, then accepts a valid one" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"

    click_on "Adicionar à lista"

    expect(page).to have_no_css("[data-service-row]")
    expect(page).to have_content(Service::DURATION_GUIDANCE_MESSAGE)

    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"

    expect(page).to have_css("[data-service-row]", count: 1)
  end

  it "refuses a 7-minute duration" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "7"

    click_on "Adicionar à lista"

    expect(page).to have_no_css("[data-service-row]")
    expect(page).to have_content(Service::DURATION_GUIDANCE_MESSAGE)
  end

  it "commits a typed-but-not-added service when Continuar is tapped" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"

    click_on "Continuar"

    expect(page).to have_css("[data-onboarding-section='working_hours']:not([hidden])")
    expect(page).to have_css("[data-service-row]", text: "Corte", visible: :all)
  end

  it "saves an in-progress edit when Continuar is tapped" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"
    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Duração", with: "60"

    click_on "Continuar com 1 serviço"

    expect(page).to have_css("[data-onboarding-section='working_hours']:not([hidden])")
    expect(find("[data-service-row]", text: "Corte", visible: :all).text(:all)).to include("1 h")
  end

  it "keeps you on the services step and shows what is missing when the draft is incomplete" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"

    click_on "Continuar"

    expect(page).to have_css("[data-onboarding-section='services']:not([hidden])")
    expect(page).to have_no_css("[data-onboarding-section='working_hours']:not([hidden])")
    expect(page).to have_content(Service::DURATION_GUIDANCE_MESSAGE)
  end

  it "counts a valid but not-yet-added draft in the Continuar label" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte social"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"

    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "50"

    expect(page).to have_button("Continuar com 2 serviços")

    fill_in "Duração", with: ""

    expect(page).to have_button("Continuar com 1 serviço")
  end

  it "does not double count the row being edited in the Continuar label" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"
    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Duração", with: "60"

    expect(page).to have_button("Continuar com 1 serviço")
  end

  it "recounts the Continuar label when an edit replaces a typed draft" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Barba"
    fill_in "Duração", with: "25"
    find_button("Continuar com 2 serviços")

    within(first("[data-service-row]")) { click_on "Editar" }

    expect(page).to have_button("Continuar com 1 serviço")
  end

  it "keeps you on the step when an edited service is blanked out" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"
    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Nome", with: ""
    fill_in "Duração", with: ""

    click_on "Continuar com 1 serviço"

    expect(page).to have_content(Service::NAME_REQUIRED_MESSAGE)
    expect(page).to have_css("[data-onboarding-section='services']:not([hidden])")
  end

  it "clears the duration warning when an edit starts" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Luzes"
    click_on "Adicionar à lista"
    find("p", text: Service::DURATION_GUIDANCE_MESSAGE)

    within(first("[data-service-row]")) { click_on "Editar" }

    expect(page).to have_field("Duração", with: "40")
    expect(page).to have_no_content(Service::DURATION_GUIDANCE_MESSAGE)
  end

  it "refuses a duration typed with letters" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40 min"

    click_on "Adicionar à lista"

    expect(page).to have_content(Service::DURATION_GUIDANCE_MESSAGE)
    expect(page).to have_no_css("[data-service-row]")
  end

  it "gives the row actions the 40px size and the card its outline button" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Adicionar à lista"

    action_size = page.evaluate_script("document.querySelector('[data-service-row] button').offsetWidth")
    next_height = page.evaluate_script("document.querySelector('[data-onboarding-section=services] [data-onboarding-target=count]').offsetHeight")

    expect(action_size).to eq(40)
    expect(next_height).to eq(50)
    expect(page).to fit_the_phone_width
  end
end
