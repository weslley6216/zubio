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

  it "traz a barra superior com o progresso e o rodape de acao em cada passo no 1440" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"

    expect(page).to have_css("span", text: "Zubio", visible: :visible)
    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
    expect(page).to have_css("[data-desktop-progress-bar]", visible: :visible)
    expect(page).to have_css("button", text: "Voltar", visible: :visible)
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    expect(page).to have_css("span", text: "Zubio", visible: :visible)
    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
    expect(page).to have_css("[data-desktop-progress-bar]", visible: :visible)
    expect(page).to have_css("button", text: "Voltar", visible: :visible)
    click_on "Pular por enquanto"

    expect(page).to have_css("span", text: "Zubio", visible: :visible)
    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
    expect(page).to have_css("[data-desktop-progress-bar]", visible: :visible)
    expect(page).to have_css("button", text: "Voltar", visible: :visible)
    click_on "Continuar"

    expect(page).to have_css("span", text: "Zubio", visible: :visible)
    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
    expect(page).to have_css("[data-desktop-progress-bar]", visible: :visible)
    expect(page).to have_css("button", text: "Voltar", visible: :visible)
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    expect(page).to have_css("span", text: "Zubio", visible: :visible)
    expect(page).to have_css("a", text: "Salvar e continuar depois", visible: :visible)
    expect(page).to have_css("[data-desktop-progress-bar]", visible: :visible)
    expect(page).to have_css("button", text: "Voltar", visible: :visible)
  end

  it "mostra a previa da marca na coluna da direita nos passos com marca" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    preview_right_of_title = <<~JS
      (() => {
        const title = [...document.querySelectorAll('h1')].find((el) => el.offsetParent !== null);
        const preview = [...document.querySelectorAll('p')].find((el) => el.textContent.trim() === "Sua página fica assim" && el.offsetParent !== null);
        return preview.getBoundingClientRect().left > title.getBoundingClientRect().left;
      })()
    JS
    click_on "Começar"

    expect(page.evaluate_script(preview_right_of_title)).to be(true)
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    expect(page.evaluate_script(preview_right_of_title)).to be(true)
    click_on "Pular por enquanto"

    expect(page.evaluate_script(preview_right_of_title)).to be(true)
    click_on "Continuar"

    expect(page.evaluate_script(preview_right_of_title)).to be(true)
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    expect(page.evaluate_script(preview_right_of_title)).to be(true)
  end

  it "sai da conta ao clicar Salvar e continuar depois" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"

    click_on "Salvar e continuar depois"

    expect(page).to have_content("Entrar no painel")
  end

  it "nao vai ao servidor entre as perguntas e publica o mesmo que o celular" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    page.driver.clear_network_traffic

    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    expect(page.driver.network_traffic.count { |exchange| exchange.request&.type?("document") }).to eq(0)

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(page).to have_content("barbearia-do-ze.zubio.com.br")
    expect(page).to have_content("1 serviço")
  end
end
