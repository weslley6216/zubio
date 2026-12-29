require "rails_helper"

RSpec.describe "Onboarding journey at 1440px", type: :system, js: true do
  it "accepts a logo dropped on the upload area" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo.png"), content_type: "image/png")

    expect(page).to have_css("[data-logo-target='preview']", visible: :visible)
  end

  it "refuses a dropped file outside the allowed types" do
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

  it "puts the seven weekdays on one line with none checked on arrival" do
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

  it "makes a shortcut check only its own days" do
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

  it "carries the top bar and the action footer on every step" do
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

  it "signs out from a question through the top bar" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"

    click_on "Salvar e continuar depois"

    expect(page).to have_content("Entrar no painel")
  end

  it "signs out from the welcome through the top bar" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    find("button", text: "Começar")

    click_on "Salvar e continuar depois"

    expect(page).to have_content("Entrar no painel")
  end

  it "refuses a dropped image above the size limit" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("[data-onboarding-section='logo']")

    page.execute_script(<<~JS, Branding::LOGO_MAX_BYTES + 1)
      const transfer = new DataTransfer()
      transfer.items.add(new File([ new Uint8Array(arguments[0]) ], "huge.png", { type: "image/png" }))
      document.querySelector('[data-action*="logo#drop"]').dispatchEvent(new DragEvent("drop", { bubbles: true, cancelable: true, dataTransfer: transfer }))
    JS

    expect(page).to have_css("[data-logo-target='state']", text: "Essa imagem não foi aceita")
    expect(page).to have_css("[data-logo-target='preview']", visible: :hidden)
  end

  it "lets the browser drop on the upload area by cancelling the dragover" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("[data-onboarding-section='logo']")

    cancelled = page.evaluate_script(<<~JS)
      !document.querySelector('[data-action*="logo#drop"]').dispatchEvent(new DragEvent("dragover", { bubbles: true, cancelable: true }))
    JS

    expect(cancelled).to be(true)
  end

  it "keeps a file dropped outside the upload area from leaving the onboarding" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"

    outcomes = page.evaluate_script(<<~JS)
      (() => {
        const file = new DataTransfer()
        file.items.add(new File([ "x" ], "logo.png", { type: "image/png" }))
        const text = new DataTransfer()
        text.setData("text/plain", "Barbearia")
        return [ file, text ].map((dataTransfer) => !document.body.dispatchEvent(new DragEvent("dragover", { bubbles: true, cancelable: true, dataTransfer })))
      })()
    JS

    expect(outcomes).to eq([ true, false ])
  end

  it "asks for the image again, in words that fit the computer, when the upload fails" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("[data-onboarding-section='logo']")
    page.execute_script("document.querySelector('[data-controller~=logo]').dataset.logoUrlValue = '/nowhere'")

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo-blue.png"), content_type: "image/png")

    expect(page).to have_css("[data-logo-target='state']", text: "Não deu para enviar a logo. Escolha a imagem de novo.")
  end

  it "never visits the server between questions and publishes what was filled in" do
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
    tenant = owner.tenant.reload
    ActsAsTenant.with_tenant(tenant) do
      expect(tenant.name).to eq("Barbearia do Zé")
      expect(Service.pluck(:name, :duration_minutes, :price_cents)).to eq([ [ "Corte", 45, 9000 ] ])
      expect(WorkingHour.distinct.order(:weekday).pluck(:weekday)).to eq([ 2, 3, 4, 5, 6 ])
      expect(WorkingHour.all.map { |hour| [ hour.opens_at.strftime("%H:%M"), hour.closes_at.strftime("%H:%M") ] }.uniq).to eq([ [ "09:00", "18:00" ] ])
      expect(tenant.branding.attributes.values_at("background_hex", "accent_hex")).to all(match(/\A#\h{6}\z/))
    end
  end
end
