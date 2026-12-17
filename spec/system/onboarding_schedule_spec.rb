require "rails_helper"

RSpec.describe "Onboarding weekday chips and lunch break", type: :system, js: true do
  it "starts with no day and no shortcut marked" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    expect(page).to have_content("Nenhum dia marcado")
    expect(page).to have_css(%(input[name="working_hours[weekdays][]"]:checked), count: 0, visible: :all)
    expect(page).to have_css(%(button[data-action="onboarding#applyShortcut"].border-ink), count: 0)
  end

  it "marks exactly the shortcut's days in one tap" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    click_on "Seg a Sex"

    expect(page).to have_content("5 dias marcados")
    expect(page.all(%(input[name="working_hours[weekdays][]"]:checked), visible: :all).map(&:value)).to contain_exactly("1", "2", "3", "4", "5")
    expect(find("button", text: "Seg a Sex", exact_text: true)[:class]).to include("border-ink")
  end

  it "replaces the marked days when another shortcut is tapped" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    click_on "Seg a Sex"

    click_on "Ter a Sáb"

    expect(page).to have_content("5 dias marcados")
    expect(page.all(%(input[name="working_hours[weekdays][]"]:checked), visible: :all).map(&:value)).to contain_exactly("2", "3", "4", "5", "6")
    expect(find("button", text: "Ter a Sáb", exact_text: true)[:class]).to include("border-ink")
    expect(find("button", text: "Seg a Sex", exact_text: true)[:class]).not_to include("border-ink")
  end

  it "drops the shortcut ring when a day is removed" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    click_on "Seg a Sex"

    find("label", text: "Seg", exact_text: true).click

    expect(page).to have_content("4 dias marcados")
    expect(find("button", text: "Seg a Sex", exact_text: true)[:class]).not_to include("border-ink")
  end

  it "reveals the lunch fields with 12:00 and 13:00 when the break turns on" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    find("label:has([data-onboarding-target='breakToggle'])").click

    expect(find("#working_hours_break_starts_at", visible: true).value).to eq("12:00")
    expect(find("#working_hours_break_ends_at", visible: true).value).to eq("13:00")
  end

  it "saves the day with the custom 11:30 to 12:45 break" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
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
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "11:30"
    fill_in "working_hours_break_ends_at", with: "12:45"

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(ActsAsTenant.with_tenant(tenant) { owner.professional.working_hours.ordered.map { |working_hour| [ working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] } })
      .to eq([ [ "09:00", "11:30" ], [ "12:45", "18:00" ] ])
  end

  it "clears the lunch and saves without a break when the toggle turns off" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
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
    find("label:has([data-onboarding-target='breakToggle'])").click
    find("label:has([data-onboarding-target='breakToggle'])").click
    find("#working_hours_break_starts_at", visible: :hidden)

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(ActsAsTenant.with_tenant(tenant) { owner.professional.working_hours.ordered.map { |working_hour| [ working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] } })
      .to eq([ [ "09:00", "18:00" ] ])
  end

  it "warns about an inverted break before publishing" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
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
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "14:00"
    fill_in "working_hours_break_ends_at", with: "12:00"

    click_on "Publicar minha página"

    expect(page).to have_content(Onboarding::Schedule::BREAK_INVERTED_MESSAGE)
    expect(page).not_to have_content("Sua página está no ar")
    expect(page).to have_css("#working_hours_break_starts_at", visible: true)
  end

  it "publishes once the warned break is fixed" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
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
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "14:00"
    fill_in "working_hours_break_ends_at", with: "12:00"
    click_on "Publicar minha página"
    find("[data-onboarding-target='breakInvertedError']")

    fill_in "working_hours_break_ends_at", with: "15:00"
    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
  end

  it "warns about a break outside the working day before publishing" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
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
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "13:00"
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "12:00"
    fill_in "working_hours_break_ends_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content(Onboarding::Schedule::BREAK_OUT_OF_BOUNDS_MESSAGE)
    expect(page).not_to have_content("Sua página está no ar")
    expect(page).to have_css("#working_hours_break_ends_at", visible: true)
  end

  it "warns to mark at least one day before publishing" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    click_on "Publicar minha página"

    expect(page).to have_content(Onboarding::Schedule::NO_WEEKDAY_MESSAGE)
    expect(page).not_to have_content("Sua página está no ar")
  end

  it "keeps the lunch fields visible with 11:30 and 12:45 after a refresh" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "11:30"
    fill_in "working_hours_break_ends_at", with: "12:45"

    page.refresh

    expect(find("#working_hours_break_starts_at", visible: true).value).to eq("11:30")
    expect(find("#working_hours_break_ends_at", visible: true).value).to eq("12:45")
    expect(find("[data-onboarding-target='breakToggle']", visible: :all)).to be_checked
  end

  it "gives each time field at least 44px of height" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    fill_in "Nome", with: "Corte"
    fill_in "Duração (minutos)", with: "45"
    fill_in "Preço (R$, opcional)", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label:has([data-onboarding-target='breakToggle'])").click

    heights = page.evaluate_script(<<~JS)
      [...document.querySelectorAll('input[type="time"]')].map((field) => field.getBoundingClientRect().height)
    JS

    expect(heights.size).to eq(4)
    expect(heights).to all(be >= 44)
    expect(page).to fit_the_phone_width
  end
end
