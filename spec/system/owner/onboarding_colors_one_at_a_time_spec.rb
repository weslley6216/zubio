require "rails_helper"

RSpec.describe "Onboarding colors one at a time", type: :system, js: true do
  let(:tenant) { create(:tenant, :onboarding) }
  let(:owner) { create(:user, :with_professional, tenant: tenant) }

  before do
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
  end

  context "when the colors come from the logo" do
    let(:combo) { Branding::Combos.new(brand: "#1E6FD0").to_a.first }

    before do
      attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
      find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
      click_on "Continuar"
      find("input[name='combo'][data-background='#{combo.background}']:checked", visible: :all)
    end

    it "arrives on Fundo with the color in use first and the preview in sight (AC1)" do
      click_on "Escolher outras cores"

      expect(page).to have_css("[data-color-tab-button='background_hex'][aria-pressed='true']", text: "Fundo")
      expect(page).to have_css("[data-color-tab='background_hex'] [data-row-option]:first-of-type input[value='#{combo.background}']:checked", visible: :all)
      expect(computed_hex("[data-color-tab='background_hex'] [data-swatch='#{combo.background}']", "backgroundColor")).to eq(combo.background)
      expect(page).to have_no_field("branding[background_hex_custom]")
      expect(page.evaluate_script("document.querySelector(\"[data-onboarding-section='colors'] [data-preview-role='book']\").getBoundingClientRect().bottom <= window.innerHeight")).to be(true)
      expect(page).to fit_the_phone_width
    end

    it "keeps every suggestion beside the color that came from the logo" do
      click_on "Escolher outras cores"

      values = all("[data-color-tab='background_hex'] [data-swatch-row] input[name='branding[background_hex]']", visible: :all).map(&:value)
      expect(values).to eq([ combo.background, *Branding::Palette::BACKGROUNDS ])
    end

    it "keeps the color in use first and marked after a reload" do
      click_on "Escolher outras cores"
      click_on "Continuar"
      page.refresh
      find("[data-onboarding-section='services']:not([hidden])")

      find("[data-onboarding-section='services'] [data-onboarding-target='back']", match: :first).click

      expect(page).to have_css("[data-color-tab='background_hex'] [data-row-option]:first-of-type input[value='#{combo.background}']:checked", visible: :all)
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#{combo.accent}']:checked", visible: :all)
    end

    it "repaints the preview in the previous color after giving up on a typed one" do
      click_on "Escolher outras cores"
      click_on "Destaque"
      click_on "Personalizar"
      fill_in "branding[accent_hex_custom]", with: "#F2B33D"
      find("[data-color-swatch-target='preview'][data-preview-accent='#F2B33D']")

      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click

      find("[data-color-swatch-target='preview'][data-preview-accent='#{combo.accent}']")
      expect(computed_hex("[data-onboarding-section='colors'] [data-preview-role='book']", "backgroundColor")).to eq(combo.accent)
    end
  end

  context "when the logo was skipped" do
    before do
      click_on "Pular por enquanto"
      click_on "Escolher outras cores"
    end

    it "switches to Destaque keeping the chosen background (AC2)" do
      find("[data-color-tab='background_hex'] [data-swatch='#1F4D3A']").click

      click_on "Destaque"

      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch]", count: Branding::Palette::ACCENTS.size)
      expect(page).to have_no_css("[data-color-tab='background_hex']")
      expect(page).to have_css("[data-color-tab-button='accent_hex'][aria-pressed='true']")
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#1F4D3A']")
    end

    it "brings the chosen tone back as the first swatch and saves it (AC3)" do
      click_on "Destaque"
      click_on "Personalizar"
      find("[data-tone-group]:not([hidden]) [data-swatch='#EE4F4F']").click

      click_on "Usar esta cor"

      expect(page).to have_no_field("branding[accent_hex_custom]")
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#EE4F4F']:checked", visible: :all)
      expect(computed_hex("[data-onboarding-section='colors'] [data-preview-role='book']", "backgroundColor")).to eq("#EE4F4F")
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "45"
      click_on "Adicionar à lista"
      click_on "Continuar com 1 serviço"
      find("label", text: "Ter", exact_text: true).click
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"
      click_on "Publicar minha página"
      expect(page).to have_current_path(%r{/final})
      expect(ActsAsTenant.with_tenant(tenant) { tenant.reload.branding.accent_hex }).to eq("#EE4F4F")
    end

    it "returns to the previous color when giving up (AC4)" do
      click_on "Destaque"
      click_on "Personalizar"
      find("[data-tone-group]:not([hidden]) [data-swatch='#EE4F4F']").click
      find("[data-color-swatch-target='preview'][data-preview-accent='#EE4F4F']")

      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click

      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#F0617A']:checked", visible: :all)
      expect(page).to have_no_css("input[value='custom']:checked", visible: :all)
      expect(page).to have_css("h1", text: "As cores da sua página")
      expect(page).to have_no_css("h1", text: "Personalizar")
      expect(computed_hex("[data-onboarding-section='colors'] [data-preview-role='book']", "backgroundColor")).to eq("#F0617A")
    end

    it "forgets the abandoned color even after a reload" do
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F4F6F8"
      find("[data-color-swatch-target='preview'][data-preview-bg='#F4F6F8']")
      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click
      find("[data-color-swatch-target='preview'][data-preview-bg='#16324A']")

      page.refresh

      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#16324A']")
    end

    it "gives the accents back their tones when a background is abandoned" do
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F4F6F8"
      find("[data-color-tab='accent_hex'] [data-swatch-row] [data-swatch='#C77583']", visible: :all, wait: 10)

      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click

      expect(page).to have_no_css("[data-color-tab='accent_hex'] [data-swatch-row] [data-swatch='#C77583']", visible: :all)
      values = all("[data-color-tab='accent_hex'] [data-swatch-row] input[name='branding[accent_hex]']", visible: :all).map(&:value)
      expect(values).to eq(Branding::Palette::ACCENTS)
    end

    it "asks for the accent swatches only once when a background is abandoned" do
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F4F6F8"
      find("[data-color-tab='accent_hex'] [data-swatch-row] [data-swatch='#C77583']", visible: :all, wait: 10)
      page.driver.clear_network_traffic

      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click
      find("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#F0617A'][data-accent]:checked", visible: :all)
      page.evaluate_async_script("setTimeout(arguments[0], 300)")
      page.driver.wait_for_network_idle

      expect(page.driver.network_traffic.count { |exchange| exchange.url&.include?("/owner/brand_accent_swatches?bg=%2316324A") }).to eq(1)
    end

    it "drops the accent swatches of an abandoned background without asking again" do
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F4F6F8"
      find("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#C77583'][data-accent]:checked", visible: :all, wait: 10)
      page.execute_script(<<~JS)
        window.accentRequests = []
        const back = document.querySelector("[data-onboarding-section='colors'] [data-onboarding-target='back']")
        const giveUp = (event) => {
          if (event.target.id !== "accent-swatches" || !event.target.src.includes("F4F6F8")) return
          document.removeEventListener("turbo:before-frame-render", giveUp, { capture: true })
          document.addEventListener("turbo:before-fetch-request", (request) => { if (request.target.id === "accent-swatches") window.accentRequests.push(request.detail.url.search) })
          back.click()
        }
        document.addEventListener("turbo:before-frame-render", giveUp, { capture: true })
        document.querySelector("input[name='branding[background_hex_custom]']").dispatchEvent(new Event("input", { bubbles: true }))
      JS

      wait_until { page.evaluate_script("window.accentRequests").any? }
      page.evaluate_async_script("setTimeout(arguments[0], 500)")
      page.driver.wait_for_network_idle

      expect(page.evaluate_script("window.accentRequests")).to contain_exactly(start_with("?bg=%2316324A&in_use=%23F0617A"))
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#F0617A'][data-accent]:checked", visible: :all)
    end

    it "leaves the accent row untouched when the color in use already comes first" do
      page.execute_script(<<~JS)
        window.accentLoads = 0
        window.removedOptions = 0
        const row = document.querySelector("[data-color-tab='accent_hex'] [data-swatch-row]")
        const observer = new MutationObserver((changes) => { window.removedOptions += changes.flatMap((change) => [ ...change.removedNodes ]).length })
        document.addEventListener("turbo:frame-render", (event) => { if (event.target.id === "accent-swatches") observer.observe(row, { subtree: true, childList: true }) })
        document.addEventListener("turbo:frame-load", (event) => { if (event.target.id === "accent-swatches") requestAnimationFrame(() => { observer.disconnect(); window.accentLoads++ }) })
        document.querySelector("turbo-frame#accent-swatches").src = "/owner/brand_accent_swatches?bg=%2316324A&selected=%23F0617A&v=2"
      JS

      wait_until { page.evaluate_script("window.accentLoads") >= 1 }

      expect(page.evaluate_script("window.removedOptions")).to eq(0)
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#F0617A']:checked", visible: :all)
    end

    it "retones the accents when the confirmed background is adjusted before they arrive" do
      held = []
      page.driver.browser.network.intercept(pattern: "*/owner/brand_*")
      page.driver.browser.on(:request) { |request| request.url.include?("bg=%23808080") ? held << request : request.continue }
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#808080"
      wait_until { held.any? { |request| request.url.include?("brand_accent_swatches") } }
      click_on "Usar esta cor"

      held.partition { |request| request.url.include?("role=background_hex") }.first.each(&:continue)
      find("[data-color-swatch-target='preview'][data-preview-bg='#858585']")
      held.reject { |request| request.url.include?("role=background_hex") }.each(&:continue)

      retoned = Branding::Palette.accent_suggestions(background: "#858585").first
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#{retoned}'][data-accent='#F0617A']:checked", visible: :all)
    end

    it "keeps the accent touched while a stylesheet was loading, even after asking again for the same background" do
      sheets = []
      tones = []
      page.driver.browser.network.intercept(pattern: "*")
      page.driver.browser.on(:request) do |request|
        if sheets.empty? && request.url.include?("swatches.css?colors=") && request.url.include?("95660F") then sheets << request
        elsif request.url.include?("role=accent_hex&hex=%23F2B33D") then tones << request
        else request.continue
        end
      end
      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click
      wait_until { sheets.any? }
      click_on "Destaque"
      find("[data-color-tab='accent_hex'] [data-swatch='#F2B33D']").click
      page.execute_script(<<~JS)
        window.accentLoads = 0
        document.addEventListener("turbo:frame-load", (event) => { if (event.target.id === "accent-swatches") window.accentLoads++ })
        document.querySelector("input[name='branding[background_hex]'][value='#F4F6F8']").dispatchEvent(new Event("change", { bubbles: true }))
      JS

      sheets.each(&:continue)
      wait_until { page.evaluate_script("window.accentLoads") >= 1 }
      tones.each(&:continue)

      retoned = Branding::Palette.accent_suggestions(background: "#F4F6F8")[Branding::Palette::ACCENTS.index("#F2B33D")]
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#{retoned}'][data-accent]:checked", visible: :all)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#{retoned}']")
    end

    it "brings back the accents made for a personalized background after a reload" do
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F5F0E6"
      find("[data-color-tab='background_hex'] [data-tone]:checked", visible: :all)
      retoned = Branding::Palette.accent_suggestions(background: "#F5F0E6")
      find("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#{retoned.last}'][data-accent]", visible: :all)
      click_on "Usar esta cor"

      page.refresh

      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#F5F0E6']")
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#{retoned.last}'][data-accent]", visible: :all)
    end

    it "accepts swatches that bring the accent already in use, however it was asked" do
      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click
      find("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#C77583'][data-accent='#F0617A']:checked", visible: :all)
      page.driver.wait_for_network_idle
      page.execute_script(<<~JS)
        window.accentRequests = 0
        document.addEventListener("turbo:before-fetch-request", (event) => { if (event.target.id === "accent-swatches") window.accentRequests++ })
        document.querySelector("turbo-frame#accent-swatches").src = "/owner/brand_accent_swatches?bg=%23F4F6F8&in_use=%23C77583&v=2"
      JS

      wait_until { page.evaluate_script("window.accentRequests") >= 1 }
      page.evaluate_async_script("setTimeout(arguments[0], 500)")
      page.driver.wait_for_network_idle

      expect(page.evaluate_script("window.accentRequests")).to eq(1)
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#C77583']:checked", visible: :all)
    end

    it "ignores the tones of an abandoned background that arrive after giving up" do
      held = []
      page.driver.browser.network.intercept(pattern: "*swatches.css*")
      page.driver.browser.on(:request) do |request|
        request.url.include?("bg=%23F4F6F8") && request.url.include?("role=accent_hex") ? held << request : request.continue
      end
      click_on "Personalizar"
      fill_in "branding[background_hex_custom]", with: "#F4F6F8"
      wait_until { held.any? }
      find("[data-color-tab='accent_hex'] [data-swatch-row] [data-swatch='#C77583']", visible: :all, wait: 10)
      page.execute_script(<<~JS)
        window.accentArrivals = 0
        document.addEventListener("turbo:frame-load", (event) => { if (event.target.id === "tones-accent_hex") window.accentArrivals++ })
      JS

      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click
      held.each(&:continue)
      wait_until { page.evaluate_script("window.accentArrivals") >= 1 }
      find("turbo-frame#tones-accent_hex[complete]:not([busy])", visible: :all)
      page.evaluate_async_script("setTimeout(arguments[0], 300)")

      values = all("[data-color-tab='accent_hex'] [data-swatch-row] input[name='branding[accent_hex]']", visible: :all).map(&:value)
      expect(values).to eq(Branding::Palette::ACCENTS)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#F0617A']")
    end

    it "keeps the chosen background when its tones were skipped while another color was asked" do
      page.execute_script(<<~JS)
        const code = document.querySelector("input[name='branding[background_hex_custom]']")
        const skipOnce = (event, color) => { if (event.target.id === "tones-background_hex") code.value = color }
        document.addEventListener("turbo:before-frame-render", (event) => skipOnce(event, "#14181F"), { capture: true, once: true })
        document.addEventListener("turbo:before-frame-render", (event) => skipOnce(event, "#1F4D3A"), { once: true })
      JS

      find("[data-color-tab='background_hex'] [data-swatch='#1F4D3A']").click

      expect(page).to have_css("[data-color-tab='background_hex'] [data-tone-group='145'] input[value='#1F4D3A']:checked", visible: :all)
      expect(page).to have_css("[data-color-tab='background_hex'] [data-swatch-row] input[value='#1F4D3A']:checked", visible: :all)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-bg='#1F4D3A']")
    end

    it "keeps the accent touched while the swatches of the new background were still loading" do
      held = []
      page.driver.browser.network.intercept(pattern: "*brand_accent_swatches*")
      page.driver.browser.on(:request) { |request| held.empty? ? held << request : request.continue }
      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click
      wait_until { held.any? }
      click_on "Destaque"
      find("[data-color-tab='accent_hex'] [data-swatch='#F2B33D']").click

      held.each(&:continue)

      retoned = Branding::Palette.accent_suggestions(background: "#F4F6F8")[Branding::Palette::ACCENTS.index("#F2B33D")]
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-swatch-row] input[value='#{retoned}']:checked", visible: :all)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#{retoned}']")
    end

    it "keeps the typed accent when it is confirmed at the moment the new swatches are drawn" do
      typed = Branding::Tones.new(role: :accent_hex, background: "#F4F6F8").nearest_valid("#4A70A9")
      held = []
      page.driver.browser.network.intercept(pattern: "*brand_accent_swatches*")
      page.driver.browser.on(:request) { |request| held.empty? ? held << request : request.continue }
      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click
      wait_until { held.any? }
      click_on "Destaque"
      click_on "Personalizar"
      fill_in "branding[accent_hex_custom]", with: "#4A70A9"
      find("turbo-frame#tones-accent_hex input[value='#{typed}']:checked", visible: :all)
      find_button("Usar esta cor")
      page.execute_script(<<~JS)
        document.addEventListener("turbo:frame-render", (event) => {
          if (event.target.id !== "accent-swatches" || window.confirmedOnRender) return
          window.confirmedOnRender = true
          Array.from(document.querySelectorAll("button")).find((button) => button.textContent.trim() === "Usar esta cor").click()
        })
      JS

      held.each(&:continue)
      wait_until { page.evaluate_script("window.confirmedOnRender") }

      expect(page).to have_no_button("Usar esta cor")
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#{typed}']:checked", visible: :all)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#{typed}']")
    end

    it "refuses to use an invalid code, keeping the screen open with the error" do
      click_on "Destaque"
      click_on "Personalizar"
      fill_in "branding[accent_hex_custom]", with: "#12"

      click_on "Usar esta cor"

      expect(page).to have_field("branding[accent_hex_custom]", with: "#12")
      expect(page).to have_css("#accent_hex-color-error", text: Components::Form::ColorCustomizer::INVALID_HEX_MESSAGE)
    end

    it "clears the invalid code when giving up" do
      click_on "Destaque"
      click_on "Personalizar"
      fill_in "branding[accent_hex_custom]", with: "#12"
      find("[data-onboarding-section='colors'] [data-onboarding-target='back']", match: :first).click

      click_on "Personalizar"

      expect(page).to have_field("branding[accent_hex_custom]", with: "#F0617A")
      expect(page).to have_no_css("[data-code][aria-invalid]")
    end

    it "publishes with a light background, moving the accent to a tone that stands out on it" do
      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click
      find("[data-color-swatch-target='preview'][data-preview-accent='#C77583']")
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "45"
      click_on "Adicionar à lista"
      click_on "Continuar com 1 serviço"
      find("label", text: "Ter", exact_text: true).click
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"

      click_on "Publicar minha página"

      expect(page).to have_current_path(%r{/final})
      colors = ActsAsTenant.with_tenant(tenant) { tenant.reload.branding.values_at(:background_hex, :accent_hex) }
      expect(colors).to eq([ "#F4F6F8", "#C77583" ])
    end

    it "retones a personalized accent when the background changes under it" do
      click_on "Destaque"
      click_on "Personalizar"
      fill_in "branding[accent_hex_custom]", with: "#4A90D9"
      find("[data-color-swatch-target='preview'][data-preview-accent='#4A90D9']")
      click_on "Usar esta cor"
      click_on "Fundo"

      find("[data-color-tab='background_hex'] [data-swatch='#F4F6F8']").click

      retoned = Branding::Tones.new(role: :accent_hex, background: "#F4F6F8").nearest_valid("#4A90D9")
      expect(page).to have_css("[data-color-tab='accent_hex'] [data-row-option]:first-of-type input[value='#{retoned}']:checked", visible: :all)
      expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#{retoned}']")
    end

    it "dresses the personalize screen like the board: own title, own button, no service cards" do
      click_on "Personalizar"

      expect(page).to have_css("h1", text: "Personalizar o fundo", count: 1)
      expect(page).to have_no_css("h1", text: "As cores da sua página")
      expect(page).to have_no_css("[data-color-tabs]")
      expect(page).to have_no_css("legend")
      expect(page).to have_no_button("Continuar")
      expect(page).to have_css("[data-screen-footer] button", text: "Usar esta cor", count: 1)
      expect(page).to have_no_css("[data-onboarding-section='colors'] [data-preview-card]")
      expect(page).to fit_the_phone_width
    end
  end

  it "keeps the accent typed on the desktop while the swatches of the new background were still loading" do
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    typed = Branding::Tones.new(role: :accent_hex, background: "#F4F6F8").nearest_valid("#4A70A9")
    retoned = Branding::Palette.accent_suggestions(background: "#F4F6F8")
    held = []
    page.driver.browser.network.intercept(pattern: "*brand_accent_swatches*")
    page.driver.browser.on(:request) { |request| held << request }
    find("fieldset[aria-label='Fundo'] [data-swatch='#F4F6F8']").click
    wait_until { held.any? }
    within("fieldset[aria-label='Destaque']") do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[accent_hex_custom]", with: "#4A70A9"
    end
    find("turbo-frame#tones-accent_hex input[value='#{typed}']:checked", visible: :all)
    page.execute_script(<<~JS)
      window.accentLoads = 0
      document.addEventListener("turbo:frame-load", (event) => { if (event.target.id === "accent-swatches") window.accentLoads++ })
    JS

    held.each(&:continue)
    wait_until { page.evaluate_script("window.accentLoads") >= 1 }

    expect(page).to have_css("turbo-frame#accent-swatches input[value='#{retoned.last}'][data-accent]", visible: :all)
    expect(page).to have_css("input[name='branding[accent_hex]'][value='custom']:checked", visible: :all)
    expect(page).to have_field("branding[accent_hex_custom]", with: typed)
    expect(page).to have_css("[data-color-swatch-target='preview'][data-preview-accent='#{typed}']")
  end

  it "keeps the stacked groups and the inline disclosure on the desktop" do
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"

    within("fieldset[aria-label='Destaque']") do
      find("label:has([data-more-toggle])").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    expect(page).to have_field("branding[accent_hex_custom]")
    expect(page).to have_css("fieldset[aria-label='Destaque'] [data-swatch-row]")
    expect(page).to have_css("fieldset[aria-label='Fundo'] [data-swatch-row]")
    expect(page).to have_no_css("[data-color-tabs]")
    expect(page).to have_no_button("Personalizar")
    expect(page).to have_no_button("Usar esta cor")
    expect(page).to have_css("h1", text: "As cores da sua página")
  end
end
