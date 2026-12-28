require "rails_helper"

RSpec.describe "Onboarding journey", type: :system, js: true do
  it "crosses the five questions without loading a page" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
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
  end

  it "publishes the page once the last question is answered" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(page).to have_content("barbearia-do-ze.zubio.com.br")
    expect(page).to have_content("1 serviço")
    open_link = find("[data-share-open]")
    expect(open_link[:href]).to eq("https://barbearia-do-ze.zubio.com.br/")
    expect(open_link[:target]).to eq("_blank")
  end

  it "keeps every answer when the schedule is refused" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "18:00"
    fill_in "working_hours_closes_at", with: "09:00"
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "12:30"
    fill_in "working_hours_break_ends_at", with: "13:30"

    click_on "Publicar minha página"

    expect(page).to have_content(Owner::OnboardingController::REFUSED)
    expect(page).to have_css(%(input[name="working_hours[weekdays][]"][value="2"]:checked), visible: :all)
    expect(find("#working_hours_break_starts_at", visible: :all).value).to eq("12:30")
    expect(find("#working_hours_break_ends_at", visible: :all).value).to eq("13:30")
    expect(find("[data-onboarding-target='breakToggle']", visible: :all)).to be_checked
    expect(find(%(img[data-logo-target="preview"]), visible: :all)[:src]).to be_present
  end

  it "finishes with the restored logo and lunch once the refused schedule is fixed" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "18:00"
    fill_in "working_hours_closes_at", with: "09:00"
    find("label:has([data-onboarding-target='breakToggle'])").click
    fill_in "working_hours_break_starts_at", with: "12:30"
    fill_in "working_hours_break_ends_at", with: "13:30"
    click_on "Publicar minha página"
    find("[data-alert]", text: Owner::OnboardingController::REFUSED)

    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"
    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(page).to have_content("09:00–12:30 · 13:30–18:00")
    expect(ActsAsTenant.with_tenant(tenant) { tenant.reload.branding.logo }).to be_attached
    expect(ActsAsTenant.with_tenant(tenant) { owner.professional.working_hours.ordered.map { |working_hour| [ working_hour.weekday, working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] } })
      .to eq((2..6).flat_map { |weekday| [ [ weekday, "09:00", "12:30" ], [ weekday, "13:30", "18:00" ] ] })
  end

  it "adds a service through the card and sees it listed above a cleared registration card" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    fill_in "Nome", with: "Corte na máquina"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "45,00"
    click_on "Adicionar à lista"

    expect(page).to have_css("[data-service-row]", text: "Corte na máquina")
    expect(page).to have_content("30 min · R$ 45,00")
    expect(find_field("Nome", with: "")).to be_present
  end

  it "goes back, changes the colour and keeps the other answers on submit" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    all("[data-combos] label[data-row-option]")[0].click
    click_on "Continuar"

    find("[data-onboarding-target='back']").click
    all("[data-combos] label[data-row-option]")[1].click
    click_on "Continuar"

    expect(page).to have_content(Views::Owner::Onboarding::Document::SERVICES_TITLE)
    expect(find_field("Nome da marca", visible: :all).value).to eq("Barbearia do Zé")
  end

  it "paints the brand initial into the emblems as the name is typed" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"

    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    expect(page).to have_content("Tem uma logo?")
    expect(page).to have_css("[data-onboarding-section='logo'] [data-brand-initial]", text: "B", exact_text: true)
  end

  it "resumes where it was left off on the same browser" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    page.refresh

    expect(page).to have_content("Tem uma logo?")
    expect(find_field("Nome da marca", visible: :all).value).to eq("Barbearia do Zé")
  end

  it "uploads the logo in the background and attaches it to its own establishment by the end" do
    other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: other_tenant)
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(page).to have_no_content(Views::Owner::Onboarding::Final::LOGO_NOTICE)
    expect(page).to have_css("main img")
    expect(ActsAsTenant.with_tenant(tenant) { tenant.reload.branding.logo }).to be_attached
    expect(ActsAsTenant.with_tenant(other_tenant) { other_tenant.branding.logo }).not_to be_attached
  end

  it "shows the chosen image as a preview, drops the 'no logo' card and fills the signed id" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    expect(page).to have_css("[data-onboarding-section='logo'] img[data-logo-target='preview']:not([hidden])")
    expect(page).to have_css("img[data-logo-target='preview']") { |preview| preview.evaluate_script("this.naturalWidth") > 0 }
    expect(page).to have_no_content(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
    expect(page).to have_css("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
  end

  it "reports the upload state while it settles" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    expect(page).to have_content("Logo enviada")
    expect(page).to have_css("[data-upload-state='done']")
    expect(page.driver.network_traffic.count { |exchange| exchange.url&.include?("/rails/active_storage/direct_uploads") }).to be_positive
  end

  it "shows 'Escolher da galeria' before a logo is chosen" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    expect(page).to have_content("Escolher da galeria")
    expect(page).to have_button("Pular por enquanto")
    expect(page).to have_no_content("Ficou boa?")
    expect(page).to have_no_css("[data-logo-card]")
  end

  it "turns the uploaded logo into the centerpiece with 'Ficou boa?' and 'Trocar imagem'" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    expect(page).to have_content("Ficou boa?")
    expect(page).to have_content("Trocar imagem")
    expect(computed("[data-logo-target='preview']", "width")).to eq("132px")
    expect(page).to have_no_button("Pular por enquanto")
    expect(page).to fit_the_phone_width
  end

  it "shows the uploaded logo beside the typed name and address, as on the public page" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    card = find("[data-logo-card]")
    expect(card).to have_content(/na sua página/i)
    expect(card).to have_content("Barbearia do Zé")
    expect(card).to have_content("barbearia-do-ze.zubio.com.br")
    expect(card.find("img")[:src]).to eq(find("[data-logo-target='preview']")[:src])
    expect(page).to fit_the_phone_width
  end

  it "repaints the page card when the owner changes the logo and after a reload" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("[data-logo-card]")
    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-upload-state='done']")

    visit current_url

    expect(page).to have_css("[data-logo-card]", text: "barbearia-do-ze.zubio.com.br")
    expect(find("[data-logo-card] img")[:src]).to include("logo-blue.png")
  end

  it "rings 'Trocar imagem' when the keyboard reaches it" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("label", text: "Trocar imagem")

    page.execute_script("[...document.querySelectorAll('label')].find((label) => label.textContent.trim() === 'Trocar imagem').querySelector('input').focus()")

    ring = page.evaluate_script("getComputedStyle([...document.querySelectorAll('label')].find((label) => label.textContent.trim() === 'Trocar imagem')).outlineStyle")
    expect(ring).to eq("solid")
  end

  it "keeps the newest choice when an older upload settles last" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    held = []
    page.driver.browser.on(:request) { |request| held << request }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")
    picker = find("input[type=file]", visible: :all, match: :first)
    picker.attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    wait_until { held.size == 1 }
    picker.attach_file(Rails.root.join("spec/fixtures/files/another-logo.png"))
    wait_until { held.size == 2 }
    held.last.continue
    find("[data-upload-state='done']")
    newest_signed_id = find("[data-logo-target='signedId']", visible: :all).value

    held.first.continue
    wait_until { page.driver.network_traffic.count { |exchange| exchange.url&.include?("/rails/active_storage/disk/") && exchange.finished? } == 2 }

    expect(page).to have_css("[data-upload-state='done']")
    expect(find("[data-logo-target='signedId']", visible: :all).value).to eq(newest_signed_id)
  end

  it "drops the previous signed id as soon as a new file starts uploading" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    picker = find("input[type=file]", visible: :all, match: :first)
    picker.attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("[data-upload-state='done']")
    page.driver.browser.on(:request) { |request| request }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")

    picker.attach_file(Rails.root.join("spec/fixtures/files/another-logo.png"))

    expect(page).to have_css("[data-upload-state='uploading']")
    expect(page).to have_css("[data-logo-target='signedId']", visible: :all) { |field| field.value.blank? }
  end

  it "forgets an accepted upload when a later file is refused" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("[data-upload-state='done']")

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/not-an-image.txt"))

    expect(page).to have_content("não foi aceita")
    expect(page).to have_no_css("[data-upload-state]", visible: :all)
    expect(find("[data-logo-target='signedId']", visible: :all).value).to be_blank
    expect(page).to have_content(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
  end

  it "holds the submit while the logo is still uploading" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    page.driver.browser.on(:request) { |request| request }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("[data-upload-state='uploading']")
    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_button("Enviando a sua logo…", disabled: true)
    expect(page).to have_no_content("Sua página está no ar")
    expect(page).to have_css("[data-upload-state='uploading']", visible: :all)
  end

  it "submits with the logo attached once the pending upload settles" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    held = nil
    page.driver.browser.on(:request) { |request| held = request }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")
    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    find("[data-upload-state='uploading']")
    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"
    click_on "Publicar minha página"
    find_button("Enviando a sua logo…", disabled: true)

    held.continue

    expect(page).to have_content("Sua página está no ar, Ana", wait: 10)
    expect(ActsAsTenant.with_tenant(tenant) { tenant.reload.branding.logo }).to be_attached
  end

  it "says the upload failed instead of pretending it was accepted" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    page.driver.browser.on(:request) { |request| request.abort }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    expect(page).to have_content("Não deu para enviar a logo")
    expect(page).to have_css("[data-upload-state='failed']")
    expect(find("[data-logo-target='signedId']", visible: :all).value).to be_blank
    expect(page).to have_css("img[data-logo-target='preview'][hidden]", visible: :all)
    expect(page).to have_content(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
  end

  it "refuses a file over the size limit before any upload starts" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    oversized = Tempfile.new([ "huge", ".png" ])
    oversized.write("0" * (Branding::LOGO_MAX_BYTES + 1))
    oversized.rewind

    find("input[type=file]", visible: :all, match: :first).attach_file(oversized.path)

    expect(page).to have_content("não foi aceita")
    expect(page.driver.network_traffic.count { |exchange| exchange.url&.include?("/rails/active_storage/direct_uploads") }).to eq(0)
    expect(page).to have_css("img[data-logo-target='preview'][hidden]", visible: :all)
  end

  it "refuses a file whose type is not in the allowlist before any upload starts" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/not-an-image.txt"))

    expect(page).to have_content("não foi aceita")
    expect(page.driver.network_traffic.count { |exchange| exchange.url&.include?("/rails/active_storage/direct_uploads") }).to eq(0)
  end

  it "keeps the colors continue button apart from the preview" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    chosen = Branding::Palette::SUGGESTIONS.fetch(:accent_hex)[2]
    click_on "Escolher outras cores"

    find("[data-swatch-row] [data-swatch='#{chosen}']").click

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#{chosen}']", visible: :all)
    expect(computed_hex("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq(chosen)
    expect(computed_hex("[data-onboarding-section='colors'] [data-preview-role='book']", "backgroundColor")).to eq(chosen)
    expect(computed_hex("[data-onboarding-section='colors'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#4F46E5")
  end

  it "carries the chosen color into the next question and its continue button" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    chosen = Branding::Palette::SUGGESTIONS.fetch(:accent_hex)[2]
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#{chosen}']").click

    click_on "Continuar"

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#{chosen}']", visible: :all)
    expect(computed_hex("[data-onboarding-section='services'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq(chosen)
    expect(computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")).to eq(chosen)
  end

  it "paints every action after the colors in the chosen accent" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    welcome_color = computed_hex("button[data-action='onboarding#next']", "backgroundColor")
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#F2B33D']").click
    click_on "Continuar"
    services_next_color = computed_hex("[data-onboarding-section='services'] button[data-action='onboarding#next']", "backgroundColor")
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar, Ana")
    expect(welcome_color).to eq("#4F46E5")
    expect(services_next_color).to eq("#F2B33D")
    expect(computed_hex("main [data-share-open]", "backgroundColor")).to eq("#F2B33D")
  end

  it "repaints the screen from a code typed behind the plus" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
    expect(find("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child").evaluate_script("getComputedStyle(this).backgroundColor"))
      .to eq("rgb(74, 144, 217)")
  end

  it "uses the typed background color for the preview panel" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    within(%(fieldset[aria-label="Fundo"])) do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    fill_in "branding[background_hex_custom]", with: "#123456"

    expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#123456']", visible: :all)
  end

  it "flags an invalid code and keeps the last valid color" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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

    fill_in "branding[accent_hex_custom]", with: "#ZZZ123"

    expect(find(%(input[name="branding[accent_hex_custom]"]))["aria-invalid"]).to eq("true")
    expect(find(%(input[name="branding[accent_hex_custom]"]))["aria-describedby"]).to eq("accent_hex-color-error")
    expect(find("#accent_hex-color-error")).to be_visible
    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
  end

  it "repaints the screen from a restored swatch after a reload" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#4FB3A9']").click
    click_on "Continuar"

    page.refresh

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4FB3A9']", visible: :all)
    find("turbo-frame#accent-swatches[complete]", visible: :all)
    expect(computed("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq("rgb(79, 179, 169)")
  end

  it "repaints the screen from a restored typed color after a reload" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
    find("turbo-frame#accent-swatches[complete]", visible: :all)
    expect(computed("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq("rgb(74, 144, 217)")
  end

  it "opens the plus without repainting the screen" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"

    within(%(fieldset[aria-label="Destaque"])) { find("label:has([data-more-toggle])").click }

    expect(page).to have_css(%(fieldset[aria-label="Destaque"] input[value="custom"]))
    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#{Branding::Palette::STARTING.fetch(:accent_hex)}']", visible: :all)
  end

  it "keeps a swatch chosen while a typed color's sheet was still loading" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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
    held = []
    page.driver.browser.network.intercept(pattern: "*preview.css*")
    page.driver.browser.on(:request) { |request| held << request }
    page.execute_script(<<~JS)
      window.previewSheets = []
      const record = (state) => (event) => {
        if (event.target.id?.startsWith("preview-sheet")) window.previewSheets.push(`${state} ${event.target.href}`)
      }
      document.addEventListener("load", record("loaded"), true)
      document.addEventListener("error", record("failed"), true)
    JS
    fill_in "branding[accent_hex_custom]", with: "#4A90D9"
    wait_until { held.any? { |request| request.url.include?("4A90D9") } }
    find("[data-swatch-row] [data-swatch='#4FB3A9']").click
    find("[data-controller~='onboarding'][data-preview-accent='#4FB3A9']", visible: :all)

    held.each(&:continue)
    wait_until { page.evaluate_script("window.previewSheets").any? { |entry| entry.start_with?("loaded") && entry.include?("%234A90D9") } }
    page.evaluate_async_script("setTimeout(arguments[0], 0)")

    expect(find("[data-controller~='onboarding']", visible: :all)["data-preview-accent"]).to eq("#4FB3A9")
  end

  it "keeps the accent swatches in place while the new sheet is still loading" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    before = first("fieldset[aria-label='Destaque'] [data-swatch]", visible: :all)["data-swatch"]

    held = []
    page.driver.browser.network.intercept(pattern: "*swatches.css*")
    page.driver.browser.on(:request) { |request| held << request }
    find("fieldset[aria-label='Fundo'] [data-swatch='#F6EEF2']").click
    wait_until { held.any? }

    expect(opaque?("fieldset[aria-label='Destaque'] [data-swatch='#{before}']")).to be(true)

    held.each(&:continue)
  end

  it "keeps the last painted color when a typed color's sheet fails to load" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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
    page.driver.browser.network.intercept(pattern: "*preview.css*")
    page.driver.browser.on(:request) { |request| request.url.include?("4A90D9") ? request.abort : request.continue }
    page.execute_script(<<~JS)
      window.previewSheets = []
      const record = (state) => (event) => {
        if (event.target.id?.startsWith("preview-sheet")) window.previewSheets.push(`${state} ${event.target.href}`)
      }
      document.addEventListener("load", record("loaded"), true)
      document.addEventListener("error", record("failed"), true)
    JS

    fill_in "branding[accent_hex_custom]", with: "#4A90D9"
    wait_until { page.evaluate_script("window.previewSheets").any? { |entry| entry.start_with?("failed") && entry.include?("%234A90D9") } }
    page.evaluate_async_script("setTimeout(arguments[0], 0)")

    expect(find("[data-controller~='onboarding']", visible: :all)["data-preview-accent"]).to eq(Branding::Palette::STARTING.fetch(:accent_hex))
  end

  it "fetches a typed color's sheet again after a failed load and repaints" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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
    attempts = 0
    page.driver.browser.network.intercept(pattern: "*preview.css*")
    page.driver.browser.on(:request) { |request| (attempts += 1) == 1 ? request.abort : request.continue }
    page.execute_script(<<~JS)
      window.previewSheets = []
      const record = (state) => (event) => {
        if (event.target.id?.startsWith("preview-sheet")) window.previewSheets.push(`${state} ${event.target.href}`)
      }
      document.addEventListener("load", record("loaded"), true)
      document.addEventListener("error", record("failed"), true)
    JS
    fill_in "branding[accent_hex_custom]", with: "#4A90D9"
    wait_until { page.evaluate_script("window.previewSheets").any? { |entry| entry.start_with?("failed") && entry.include?("%234A90D9") } }
    page.evaluate_async_script("setTimeout(arguments[0], 0)")

    fill_in "branding[accent_hex_custom]", with: "#4A90D9"

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
    expect(find("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child").evaluate_script("getComputedStyle(this).backgroundColor"))
      .to eq("rgb(74, 144, 217)")
  end

  it "labels a service on the client before it is ever sent" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80"
    click_on "Adicionar à lista"

    expect(find("[data-service-meta]", visible: :all).text(:all)).to eq("1 h · R$ 80,00")
  end

  it "labels a service the same way after a server refusal" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label", text: "Ter", exact_text: true).click
    fill_in "working_hours_opens_at", with: "18:00"
    fill_in "working_hours_closes_at", with: "09:00"

    click_on "Publicar minha página"

    expect(page).to have_content(Owner::OnboardingController::REFUSED)
    expect(find("[data-service-meta]", visible: :all).text(:all)).to eq("1 h · R$ 80,00")
  end

  it "labels every price shape on the client" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    [ "80", "80,5", "1.200", "", "abc" ].each_with_index do |price, index|
      fill_in "Nome", with: "Service #{index}"
      fill_in "Duração", with: "30"
      fill_in "Preço", with: price
      click_on "Adicionar à lista"
    end

    expect(all("[data-service-meta]", visible: :all).map { |meta| meta.text(:all) }).to eq([
      "30 min · R$ 80,00",
      "30 min · R$ 80,50",
      "30 min · R$ 1.200,00",
      "30 min · #{Service::Price::UNPRICED_LABEL}",
      "30 min · #{Service::Price::UNPRICED_LABEL}"
    ])
  end

  it "labels every price shape the same way after a server refusal" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    [ "80", "80,5", "1.200", "", "abc" ].each_with_index do |price, index|
      fill_in "Nome", with: "Service #{index}"
      fill_in "Duração", with: "30"
      fill_in "Preço", with: price
      click_on "Adicionar à lista"
    end
    click_on "Continuar com 5 serviços"
    find("label", text: "Ter", exact_text: true).click
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content(Owner::OnboardingController::REFUSED)
    expect(all("[data-service-meta]", visible: :all).map { |meta| meta.text(:all) }).to eq([
      "30 min · R$ 80,00",
      "30 min · R$ 80,50",
      "30 min · R$ 1.200,00",
      "30 min · #{Service::Price::UNPRICED_LABEL}",
      "30 min · #{Service::Price::UNPRICED_LABEL}"
    ])
  end

  it "keeps the service in the list, marked for editing, with its values in the card" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80,00"
    click_on "Adicionar à lista"

    within(all("[data-service-row]").last) { click_on "Editar" }

    expect(page).to have_css("[data-service-row][data-editing='true']", text: "Corte + barba")
    expect(page).to have_css("[data-service-row]", count: 2)
    expect(find_field("Nome").value).to eq("Corte + barba")
    expect(find_field("Duração").value).to eq("60")
  end

  it "keeps the edited service in its place with the new values" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80,00"
    click_on "Adicionar à lista"

    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Preço", with: "55,00"
    click_on "Salvar alterações"

    expect(all("[data-service-name]").map(&:text)).to eq([ "Corte", "Corte + barba" ])
    expect(all("[data-service-meta]").map(&:text)).to eq([ "30 min · R$ 55,00", "1 h · R$ 80,00" ])
  end

  it "discards an unconfirmed edit when another service is picked for editing" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80,00"
    click_on "Adicionar à lista"

    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Preço", with: "55,00"
    within(all("[data-service-row]").last) { click_on "Editar" }
    fill_in "Preço", with: "95,00"
    click_on "Salvar alterações"

    expect(all("[data-service-meta]").map(&:text)).to eq([ "30 min · R$ 40,00", "1 h · R$ 95,00" ])
    expect(page).to have_no_css("[data-service-row][data-editing]", visible: :all)
  end

  it "leaves editing when the service being edited is removed" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80,00"
    click_on "Adicionar à lista"

    within(first("[data-service-row]")) { click_on "Editar" }
    within(first("[data-service-row]")) { click_on "Remover" }
    fill_in "Nome", with: "Barba"
    fill_in "Duração", with: "20"
    fill_in "Preço", with: "30,00"
    click_on "Adicionar à lista"

    expect(all("[data-service-name]").map(&:text)).to eq([ "Corte + barba", "Barba" ])
    expect(page).to have_css("[data-onboarding-target='commitLabel']", text: "Adicionar à lista")
  end

  it "drops the server's error from a refused service once it is edited and saved" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "abc"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label", text: "Ter", exact_text: true).click
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"
    click_on "Publicar minha página"
    find("[data-service-row]", text: Service::PRICE_UNREADABLE_MESSAGE)

    within(first("[data-service-row]")) { click_on "Editar" }
    fill_in "Preço", with: "80,00"
    click_on "Salvar alterações"

    expect(first("[data-service-row]")).to have_text("30 min · R$ 80,00")
    expect(first("[data-service-row]")).to have_no_text(Service::PRICE_UNREADABLE_MESSAGE)
  end

  it "clears the missing-name warning when a service is picked for editing" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    click_on "Adicionar à lista"
    find("body", text: Service::NAME_REQUIRED_MESSAGE)

    within(first("[data-service-row]")) { click_on "Editar" }

    expect(find_field("Nome")["aria-invalid"]).to be_nil
    expect(page).to have_no_content(Service::NAME_REQUIRED_MESSAGE)
  end

  it "clears the missing-name warning when leaving the services step" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    click_on "Adicionar à lista"
    find("body", text: Service::NAME_REQUIRED_MESSAGE)

    find("[data-onboarding-target='back']").click

    expect(page).to have_css("[data-onboarding-section='colors']:not([hidden])")
    expect(find("#service_name", visible: :all)["aria-invalid"]).to be_nil
    expect(page.evaluate_script("document.getElementById('service_name-error').hidden")).to be(true)
  end

  it "keeps the service with its previous values when leaving the step mid-edit" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "30"
    fill_in "Preço", with: "40,00"
    click_on "Adicionar à lista"
    fill_in "Nome", with: "Corte + barba"
    fill_in "Duração", with: "60"
    fill_in "Preço", with: "80,00"
    click_on "Adicionar à lista"

    within(all("[data-service-row]").last) { click_on "Editar" }
    fill_in "Preço", with: "95,00"
    find("[data-onboarding-target='back']").click

    expect(page).to have_css("[data-onboarding-section='colors']:not([hidden])")
    expect(page).to have_css("[data-service-row]", count: 2, visible: :all)
    expect(find("[data-service-row]", text: "Corte + barba", visible: :all).text(:all)).to include("1 h · R$ 80,00")
    expect(page).to have_no_css("[data-service-row][data-editing='true']", visible: :all)
  end

  it "flags the name field as required when adding without a name" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    click_on "Adicionar à lista"

    expect(find_field("Nome")["aria-invalid"]).to eq("true")
    expect(page).to have_content(Service::NAME_REQUIRED_MESSAGE)
    expect(page).to have_no_css("[data-service-row]", visible: :all)
  end

  it "asks name, logo, colors, services then working hours" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"

    expect(page).to have_field("Nome da marca")
    expect(computed_hex("[data-onboarding-section='name'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq("#4F46E5")

    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    expect(page).to have_content("Tem uma logo?")
    expect(computed_hex("[data-onboarding-section='logo'] [data-progress-bar] > div:first-child", "backgroundColor")).to eq("#4F46E5")

    click_on "Pular por enquanto"

    expect(page).to have_css("turbo-frame#color-combos")
    expect(computed_hex("[data-onboarding-section='colors'] button[data-action='onboarding#next']", "backgroundColor")).to eq("#4F46E5")
    expect(computed_hex("[data-onboarding-section='colors'] [data-progress-bar] > div:first-child", "backgroundColor")).not_to eq("#4F46E5")

    click_on "Continuar"

    expect(page).to have_content(Views::Owner::Onboarding::Document::SERVICES_TITLE)

    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"

    expect(page).to have_css("[data-schedule-card]")
  end

  it "suggests colors drawn from a blue logo, and the default suggestions without a logo" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    default_backgrounds = Branding::Combos.new(brand: nil).to_a.map(&:background)
    expect(all("[data-combos] label[data-row-option] input[name='combo']", visible: :all).map { |radio| radio["data-background"] })
      .to eq(default_backgrounds)

    find("[data-onboarding-target='back']").click
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    click_on "Continuar"

    blue_backgrounds = Branding::Combos.new(brand: "#1E6FD0").to_a.map(&:background)
    expect(page).to have_css("[data-combos] input[name='combo'][data-background='#{blue_backgrounds.first}']", visible: :all)
    expect(all("[data-combos] label[data-row-option] input[name='combo']", visible: :all).map { |radio| radio["data-background"] })
      .to eq(blue_backgrounds)
  end

  it "explains that the accent tones were adjusted to the background" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"

    expect(page).to have_no_css("[data-accent-advice]")

    within(%(fieldset[aria-label="Fundo"])) do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    fill_in "branding[background_hex_custom]", with: "#F0617A"

    expect(page).to have_css("[data-accent-advice]")
  end

  it "shows the owner's own page in the preview" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    preview = find("[data-color-swatch-target='preview']")

    expect(preview).to have_content("Barbearia do Zé")
    expect(preview).to have_content(Components::Owner::Onboarding::Preview::PREVIEW_PROMPT)
    expect(preview).to have_content(Components::Owner::Onboarding::Preview::PREVIEW_SERVICE_NAME, count: 2)
    expect(preview).to have_content(Components::Owner::Onboarding::Preview::PREVIEW_BOOK)
    expect(preview).to have_css("[data-brand-initial]", text: "B")
    expect(page).to fit_the_phone_width
  end

  it "shows the uploaded logo in the preview in place of the initial" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }

    click_on "Continuar"

    preview = find("[data-color-swatch-target='preview']")
    expect(preview).to have_css("img[data-brand-logo-slot][src^='blob:']")
    expect(preview).to have_no_css("[data-brand-initial]")
  end

  it "rings the combination the preview is wearing when there is no logo" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    click_on "Pular por enquanto"

    ringed = find("input[name='combo']:checked", visible: :all)
    preview = find("[data-color-swatch-target='preview']")
    expect([ ringed["data-background"], ringed["data-accent"] ]).to eq([ preview["data-preview-bg"], preview["data-preview-accent"] ])
  end

  it "only says the colors match the logo when there is a logo" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    expect(page).to have_content(Components::Owner::BrandQuestion::Colors::SUBTITLE)
    expect(page).to have_no_content(Components::Owner::BrandQuestion::Colors::SUGGEST_SUBTITLE)

    find("[data-onboarding-target='back']").click
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    click_on "Continuar"

    expect(page).to have_content(Components::Owner::BrandQuestion::Colors::SUGGEST_SUBTITLE)
    expect(page).to have_no_content(Components::Owner::BrandQuestion::Colors::SUBTITLE)
  end

  it "keeps the owner's own colors after a reload, even with a logo that suggests others" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#1F4D3A']").click
    find("[data-swatch-row] [data-swatch='#F2B33D']").click
    find("[data-controller~='onboarding'][data-preview-bg='#1F4D3A'][data-preview-accent='#F2B33D']")

    page.refresh

    blue_background = Branding::Combos.new(brand: "#1E6FD0").to_a.first.background
    expect(page).to have_css("input[name='combo'][data-background='#{blue_background}']", visible: :all)
    expect(page).to have_css("[data-controller~='onboarding'][data-preview-bg='#1F4D3A'][data-preview-accent='#F2B33D']")
    expect(page).to have_css("fieldset[aria-label='Fundo']")
  end

  it "keeps the owner's own colors when the logo changes afterwards" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    find("[data-swatch-row] [data-swatch='#1F4D3A']").click
    find("[data-controller~='onboarding'][data-preview-bg='#1F4D3A']")
    find("[data-onboarding-target='back']").click

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)

    blue_background = Branding::Combos.new(brand: "#1E6FD0").to_a.first.background
    expect(page).to have_css("input[name='combo'][data-background='#{blue_background}']", visible: :all)
    expect(page).to have_css("[data-controller~='onboarding'][data-preview-bg='#1F4D3A']")
  end

  it "reopens on the suggestions, with the chosen one ringed, after a reload" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    chosen = Branding::Combos.new(brand: "#1E6FD0").to_a.last
    find("label:has(input[name='combo'][data-background='#{chosen.background}'])").click
    find("[data-controller~='onboarding'][data-preview-bg='#{chosen.background}'][data-preview-accent='#{chosen.accent}']")

    page.refresh

    expect(page).to have_css("input[name='combo'][data-background='#{chosen.background}']:checked", visible: :all)
    expect(page).to have_css("[data-controller~='onboarding'][data-preview-bg='#{chosen.background}'][data-preview-accent='#{chosen.accent}']")
    expect(page).to have_button("Escolher outras cores")
  end

  it "swaps the preview logo when the owner picks another one after a refused submit" do
    tenant = create(:tenant, :onboarding)
    create(:branding, :with_logo, tenant: tenant)
    owner = create(:user, :with_professional, tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"

    expect(page).to have_css("[data-color-swatch-target='preview'] img[data-brand-logo][src^='blob:']")
  end

  it "keeps each establishment's draft to itself on the same browser" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    other_owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("h1", text: "Tem uma logo?")

    sign_in_owner(other_owner)
    other_name = find_field("Nome da marca", visible: :all).value
    other_opens_on_welcome = page.has_button?("Começar")
    visit "http://#{owner.tenant.subdomain}.zubio.com.br#{owner_onboarding_path}"

    expect(other_name).to eq("")
    expect(other_opens_on_welcome).to be(true)
    expect(page).to have_css("[data-onboarding-section='logo']:not([hidden])")
    expect(find_field("Nome da marca", visible: :all).value).to eq("Barbearia do Zé")
  end

  it "goes back to the default suggestions when the new logo is refused" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    blue_background = Branding::Combos.new(brand: "#1E6FD0").to_a.first.background
    find("input[name='combo'][data-background='#{blue_background}']", visible: :all)

    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/not-an-image.txt"), make_visible: true)
    click_on "Continuar"

    expect(page).to have_css("input[name='combo'][data-background='#{Branding::Palette::STARTING.fetch(:background_hex)}']:checked", visible: :all)
  end

  it "paints the generated card inside each combination" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"

    card = Branding::Combos.new(brand: nil).to_a.first.card

    expect(computed_hex("[data-combos] label:first-of-type [data-swatch] > [data-swatch]", "backgroundColor")).to eq(card)
  end

  it "keeps the more button in the swatch row when the tone advice shows up" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"

    find("[data-swatch-row] [data-swatch='#F6EEF2']").click
    find("[data-accent-advice]")

    tops = page.evaluate_script(<<~JS)
      [...document.querySelectorAll("fieldset[aria-label='Destaque'] [data-swatch-row] label")].map((label) => Math.round(label.getBoundingClientRect().top))
    JS
    expect(tops.size).to eq(6)
    expect(tops.uniq.size).to eq(1)
  end

  it "lets the owner ignore the suggestions and pick or personalize a color" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"

    chosen = Branding::Palette::SUGGESTIONS.fetch(:background_hex)[1]
    within(%(fieldset[aria-label="Fundo"])) { choose(option: chosen, allow_label_click: true) }

    expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#{chosen}']", visible: :all)

    within(%(fieldset[aria-label="Destaque"])) do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    fill_in "branding[accent_hex_custom]", with: "#4A90D9"

    expect(page).to have_css("[data-controller~='onboarding'][data-preview-accent='#4A90D9']", visible: :all)
  end

  it "resumes at the question where the owner stopped, in the new order" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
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

    page.refresh

    expect(page).to have_css("[data-onboarding-section='working_hours']:not([hidden])")
    expect(find_field("Nome da marca", visible: :all).value).to eq("Barbearia do Zé")
    expect(find("[data-service-row]", visible: :all).text(:all)).to include("Corte")
  end
end
