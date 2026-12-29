require "rails_helper"

RSpec.describe "Onboarding layout on a computer", type: :system, js: true do
  let(:layout) do
    <<~JS
      (() => {
        const visible = (element) => element.offsetParent !== null
        const section = [...document.querySelectorAll('[data-onboarding-target="section"]')].find(visible)
        const heading = section.querySelector("h1")
        const preview = [...section.querySelectorAll("[data-preview-column]")].find(visible)
        const footer = section.querySelector("[data-screen-footer]")
        const rect = (element) => element.getBoundingClientRect()
        return {
          section: section.dataset.onboardingSection,
          title: [ rect(heading).left, rect(heading).top ].map(Math.round),
          font: getComputedStyle(heading).fontSize,
          preview: [ rect(preview).left, rect(preview).top, rect(preview).width ].map(Math.round),
          previewReachesFooter: Math.abs(rect(preview).bottom - rect(footer).top) < 1,
          previewBackground: getComputedStyle(preview).backgroundColor,
          contentClearsPreview: rect(section.querySelector("[data-content-column]")).right <= rect(preview).left,
          overflows: document.documentElement.scrollWidth > innerWidth,
          group: section.querySelector("[data-desktop-progress]").innerText.split("\\n").filter(Boolean)
        }
      })()
    JS
  end

  it "places the question and the preview column where the boards draw them on every step" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)

    layouts = []
    click_on "Começar"
    layouts << page.evaluate_script(layout)
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    find("[data-onboarding-section='logo']")
    layouts << page.evaluate_script(layout)
    click_on "Pular por enquanto"
    find("[data-onboarding-section='colors']")
    layouts << page.evaluate_script(layout)
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    click_on "Adicionar à lista"
    layouts << page.evaluate_script(layout)
    click_on "Continuar com 1 serviço"
    find("[data-onboarding-section='working_hours']")
    layouts << page.evaluate_script(layout)

    shared = { "title" => [ 80, 124 ], "font" => "36px", "preview" => [ 820, 72, 620 ], "previewReachesFooter" => true,
      "previewBackground" => "rgb(233, 238, 243)", "contentClearsPreview" => true, "overflows" => false }
    expect(layouts).to eq([
      shared.merge("section" => "name", "group" => [ "Sua marca", "1 de 5" ]),
      shared.merge("section" => "logo", "group" => [ "Sua marca", "2 de 5" ]),
      shared.merge("section" => "colors", "group" => [ "Sua marca", "3 de 5" ]),
      shared.merge("section" => "services", "group" => [ "O que você cobra", "4 de 5" ]),
      shared.merge("section" => "working_hours", "group" => [ "Quando você atende", "5 de 5" ])
    ])
  end

  it "centers the welcome in the space below the top bar" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    find("button", text: "Começar")

    margins = page.evaluate_script(<<~JS)
      (() => {
        const stack = document.querySelector("[data-welcome-stack]").getBoundingClientRect()
        const button = [...document.querySelectorAll("button")].find((element) => element.textContent === "Começar").getBoundingClientRect()
        return { left: Math.round(stack.left), offset: Math.abs((stack.top - 72) - (innerHeight - button.bottom)) }
      })()
    JS

    expect(margins["left"]).to eq(440)
    expect(margins["offset"]).to be <= 1
  end

  [ [ 1024, 768 ], [ 1280, 800 ] ].each do |width, height|
    it "keeps the service form and the preview apart on a #{width}px screen" do
      owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: width, height: height)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      find("[data-onboarding-section='services']")

      geometry = page.evaluate_script(<<~JS)
        (() => {
          const price = document.querySelector("#service_price").parentElement.getBoundingClientRect()
          const add = document.querySelector('[data-action="onboarding#addService"]')
          const row = add.getBoundingClientRect()
          return {
            sameRow: Math.abs(row.bottom - price.bottom) < 1,
            clearsPrice: row.left >= price.right,
            labelFits: add.scrollWidth <= add.clientWidth && row.height <= 50
          }
        })()
      JS

      expect(geometry).to eq("sameRow" => true, "clearsPrice" => true, "labelFits" => true)
      expect(page.evaluate_script(layout)).to include("contentClearsPreview" => true, "overflows" => false)
    end

    it "keeps the final screen inside a #{width}px screen" do
      tenant = create(:tenant, name: "Barbearia do Zé")
      owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
      sign_in_owner(owner)
      emulate_desktop_screen(width: width, height: height)

      visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"
      find("[data-share-open]")
      edges = page.evaluate_script(<<~JS)
        (() => {
          const card = document.querySelector("[data-controller='clipboard']").getBoundingClientRect()
          const rows = [...document.querySelectorAll("[data-summary-row]")].map((row) => row.getBoundingClientRect())
          return { overlaps: rows.some((row) => row.left < card.right), right: innerWidth - Math.max(...rows.map((row) => row.right)), left: card.left }
        })()
      JS

      expect(edges["overlaps"]).to be(false)
      expect(edges["right"]).to eq(edges["left"])
    end
  end

  it "lists the added services below the form with their count" do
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
    click_on "Adicionar à lista"
    find("[data-service-row]")

    order = page.evaluate_script(<<~JS)
      (() => {
        const top = (selector) => document.querySelector(selector).getBoundingClientRect().top
        return top("[data-new-service-card]") < top("[data-services-count]") && top("[data-services-count]") < top("[data-service-row]")
      })()
    JS

    expect(order).to be(true)
    expect(page).to have_css("[data-services-count]", text: /na lista/i)
  end

  it "shows the page address and four cards in the preview" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"

    fill_in "Nome da marca", with: "Barbearia do Zé"

    within("[data-onboarding-section='name'] [data-preview-column]") do
      expect(page).to have_content(/prévia da sua página/i)
      expect(page).to have_css("[data-preview-address]", text: "barbearia-do-ze.zubio.com.br")
      expect(page).to have_css("[data-brand-name]", text: "Barbearia do Zé")
      expect(page).to have_css("[data-preview-blank-card]", count: 4)
    end
    click_on "Continuar"
    click_on "Pular por enquanto"
    within("[data-onboarding-section='colors'] [data-preview-column]") do
      expect(page).to have_css("[data-preview-address]", text: "barbearia-do-ze.zubio.com.br")
      expect(page).to have_css("[data-preview-card]", count: 4)
    end
  end

  it "shows the chosen logo in the preview of every following step, even after a reload" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo-blue.png"), content_type: "image/png")

    expect(page).to have_css("[data-onboarding-section='logo'] [data-preview-column] img[data-brand-logo-slot][src^='blob:']")
    expect(page).to have_no_css("[data-onboarding-section='logo'] [data-preview-column] [data-brand-initial]")
    find("[data-upload-state='done']")
    click_on "Continuar"
    click_on "Continuar"
    expect(page).to have_css("[data-onboarding-section='services'] [data-preview-column] img[data-brand-logo-slot][src^='blob:']")
    page.refresh
    expect(page).to have_css("[data-onboarding-section='services'] [data-preview-column] img[data-brand-logo-slot][src*='/rails/active_storage/']")
  end

  it "returns the preview to the initial when the next image is refused" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo-blue.png"), content_type: "image/png")
    find("[data-onboarding-section='logo'] [data-preview-column] img[data-brand-logo-slot]")

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/not-an-image.txt"), content_type: "text/plain")

    expect(page).to have_css("[data-onboarding-section='logo'] [data-preview-column] [data-brand-initial]", text: "B")
    expect(page).to have_no_css("[data-onboarding-section='logo'] [data-preview-column] img[data-brand-logo-slot]")
  end

  it "draws the final screen with the top bar, the badge beside the title and one link card" do
    tenant = create(:tenant, name: "Barbearia do Zé")
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)

    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_onboarding_final_path}"
    find("[data-share-open]")
    final = page.evaluate_script(<<~JS)
      (() => {
        const rect = (selector) => document.querySelector(selector).getBoundingClientRect()
        const card = document.querySelector("[data-controller='clipboard']")
        return {
          bar: Math.round(rect("[data-desktop-top-bar]").height),
          badge: Math.round(rect("[data-final-badge]").width),
          badgeBesideTitle: rect("[data-final-badge]").right < rect("h1").left,
          card: [ card.getBoundingClientRect().left, card.getBoundingClientRect().width ],
          nestedBorder: getComputedStyle(card.parentElement).borderTopWidth
        }
      })()
    JS

    expect(final).to eq("bar" => 72, "badge" => 64, "badgeBesideTitle" => true, "card" => [ 200, 540 ], "nestedBorder" => "0px")
    expect(page).to have_css("[data-controller='clipboard']", text: /seu link/i)
  end

  it "centers the hours in their fields without the browser clock" do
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
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("[data-weekday-chips]")

    browser = page.driver.browser.page
    browser.command("DOM.getDocument", depth: 0)
    search = browser.command("DOM.performSearch", query: "[pseudo='-webkit-datetime-edit']", includeUserAgentShadowDOM: true)
    texts = browser.command("DOM.getSearchResults", searchId: search["searchId"], fromIndex: 0, toIndex: 2)["nodeIds"]
    lefts, rights = texts.map { |node| browser.command("DOM.getBoxModel", nodeId: node)["model"]["content"].values_at(0, 2) }.transpose
    fields = page.evaluate_script("['opens_at', 'closes_at'].map((name) => document.querySelector('#working_hours_' + name).getBoundingClientRect()).map((box) => [ box.left, box.right ])")

    gaps = fields.each_with_index.map { |(left, right), index| [ lefts[index] - left, right - rights[index] ] }
    expect(gaps.map(&:min)).to all(be > 40)
    expect(gaps.map { |before, after| (before - after).abs }).to all(be <= 2)
  end

  it "gives the logout link a 44px target centered in the top bar" do
    sign_in_owner(create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding)))
    emulate_desktop_screen(width: 1024, height: 768)
    find("button", text: "Começar")

    link = page.evaluate_script("(({ top, height }) => ({ center: top + height / 2, height }))([...document.querySelectorAll('a')].find((element) => element.textContent === 'Salvar e continuar depois' && element.offsetParent).getBoundingClientRect())")

    expect(link["height"]).to eq(44)
    expect(link["center"]).to be_within(1).of(36)
  end

  it "leaves the color settings page in a single column" do
    tenant = create(:tenant, name: "Barbearia do Zé")
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: tenant)
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)

    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_brand_colors_path}"
    find("h1", text: "As cores da sua página")
    settings = page.evaluate_script(<<~JS)
      (() => {
        const heading = document.querySelector("#form-heading")
        const preview = document.querySelector('[data-color-swatch-target="preview"]')
        return { below: preview.getBoundingClientRect().top > heading.getBoundingClientRect().bottom, sameLeft: preview.getBoundingClientRect().left === heading.getBoundingClientRect().left, font: getComputedStyle(heading).fontSize }
      })()
    JS

    expect(settings).to eq("below" => true, "sameLeft" => true, "font" => "26px")
    expect(page).to have_content(/sua página fica assim/i)
  end
end
