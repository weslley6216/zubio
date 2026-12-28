require "rails_helper"

RSpec.describe "Onboarding journey at 1440px", type: :system, js: true do
  it "aceita a logo arrastada para a area de upload no desktop" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo.png"), content_type: "image/png")

    expect(page).to have_css("[data-logo-target='preview']", visible: :visible)
  end

  it "recusa no drop uma imagem fora da allowlist" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/not-an-image.txt"), content_type: "text/plain")

    expect(page).to have_css("[data-logo-target='state']", text: "Essa imagem não foi aceita")
    expect(page).to have_css("[data-logo-target='preview']", visible: :hidden)
  end

  it "poe os sete dias numa linha no desktop, nada marcado ao chegar" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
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

    tops = page.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll('[data-weekday-chips] > label')).map(el => el.getBoundingClientRect().top)
    JS

    expect(tops.uniq.size).to eq(1)
    expect(page).to have_css(%(input[name="working_hours[weekdays][]"]:checked), count: 0, visible: :all)
  end

  it "faz cada atalho marcar so os seus dias no desktop" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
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

    click_on "Seg a Sex"

    expect(page.all(%(input[name="working_hours[weekdays][]"]:checked), visible: :all).map(&:value)).to contain_exactly("1", "2", "3", "4", "5")
  end
end
