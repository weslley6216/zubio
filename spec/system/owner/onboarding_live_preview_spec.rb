require "rails_helper"

RSpec.describe "Onboarding live preview", type: :system, js: true do
  context "serviços" do
    it "AC1: draws the listed service compactly and retires the placeholder card" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte social"
      fill_in "Duração", with: "40"
      fill_in "Preço", with: "50,00"
      click_on "Adicionar à lista"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(find("[data-preview-card-name]").text).to eq("Corte social")
        expect(find("[data-preview-card-duration]").text).to eq("40 min")
        expect(find("[data-preview-card-price]").text).to eq("R$ 50")
        expect(page).to have_no_content(Components::Owner::Onboarding::Preview::PREVIEW_SERVICE_NAME)
      end
    end

    it "AC2: shows the in-progress draft with a dashed accent outline" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Barba"
      fill_in "Duração", with: "25"

      card_selector = "[data-onboarding-section='services'] [data-preview-column] [data-preview-card]".to_json
      expect(page.evaluate_script("getComputedStyle(document.querySelector(#{card_selector})).outlineStyle")).to eq("dashed")
    end

    it "AC2: drops the dashed outline once the draft joins the list" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Barba"
      fill_in "Duração", with: "25"
      click_on "Adicionar à lista"

      card_selector = "[data-onboarding-section='services'] [data-preview-column] [data-preview-card]".to_json
      expect(page.evaluate_script("getComputedStyle(document.querySelector(#{card_selector})).outlineStyle")).to eq("none")
    end

    it "AC3: follows an edited price and a removal" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "40"
      fill_in "Preço", with: "50,00"
      click_on "Adicionar à lista"
      within(first("[data-service-row]")) { click_on "Editar" }
      fill_in "Preço", with: "70,00"
      click_on "Salvar alterações"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(find("[data-preview-card-price]").text).to eq("R$ 70")
      end

      within(first("[data-service-row]")) { click_on "Remover" }

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(page).to have_no_css("[data-preview-card]")
      end
    end

    it "AC4: shows a price-less service as consult-only" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "40"
      click_on "Adicionar à lista"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(find("[data-preview-card-price]").text).to eq("Sob consulta")
      end
    end

    it "AC5: shows four blank placeholders with no services yet" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(page).to have_css("[data-preview-blank-card]", count: 4)
        expect(page).to have_no_css("[data-preview-card]")
      end
    end

    it "AC5: swaps the blank placeholders for a card once a service is added" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "40"
      click_on "Adicionar à lista"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(page).to have_css("[data-preview-card]", count: 1)
        expect(page).to have_no_css("[data-preview-blank-card]")
      end
    end

    it "AC8: never turns a typed name into markup" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "<b>Corte</b>"
      fill_in "Duração", with: "40"
      click_on "Adicionar à lista"

      within("[data-onboarding-section='services'] [data-preview-column]") do
        expect(find("[data-preview-card-name]").text).to eq("<b>Corte</b>")
        expect(page).to have_no_css("[data-preview-card-name] b")
      end
    end
  end

  context "dias e horários" do
    it "AC6: mirrors the days and the hour range in the prompt line" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "40"
      click_on "Continuar com 1 serviço"

      within("[data-onboarding-section='working_hours'] [data-preview-column]") do
        expect(find("[data-preview-prompt]").text).to eq("Horários a definir")
      end

      click_on "Seg a Sex"
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"

      within("[data-onboarding-section='working_hours'] [data-preview-column]") do
        expect(find("[data-preview-prompt]").text).to eq("Seg a Sex · 09:00–18:00")
      end
    end

    it "AC7: reopens already drawn after a refresh, with no new action" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      emulate_desktop_screen(width: 1440)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"
      fill_in "Nome", with: "Corte"
      fill_in "Duração", with: "40"
      click_on "Adicionar à lista"
      click_on "Continuar com 1 serviço"
      click_on "Seg a Sex"
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"

      page.refresh

      within("[data-onboarding-section='working_hours'] [data-preview-column]") do
        expect(find("[data-preview-card-name]").text).to eq("Corte")
        expect(find("[data-preview-prompt]").text).to eq("Seg a Sex · 09:00–18:00")
      end
    end
  end

  context "celular" do
    it "AC9: keeps the phone screen free of the preview column" do
      owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
      sign_in_owner(owner)
      click_on "Começar"
      fill_in "Nome da marca", with: "Barbearia do Zé"
      click_on "Continuar"
      click_on "Pular por enquanto"
      click_on "Continuar"

      expect(page).to have_css("[data-onboarding-section='services'] [data-preview-column]", visible: :hidden)
      expect(page).to fit_the_phone_width
    end
  end
end
