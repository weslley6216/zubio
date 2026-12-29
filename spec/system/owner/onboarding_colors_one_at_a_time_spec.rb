require "rails_helper"

RSpec.describe "Onboarding colors one at a time", type: :system, js: true do
  it "shows one color per tab, lets the owner switch, personalize and give up (AC1-AC4)" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    combo = Branding::Combos.new(brand: "#1E6FD0").to_a.first

    click_on "Escolher outras cores"

    expect(find(%([data-color-tab-button="background_hex"]))["class"]).to include("bg-ink")
    first_background = find(%([data-color-tab="background_hex"] [data-swatch-row] [data-swatch]), match: :first, visible: :all)
    expect(first_background["data-swatch"]).to eq(combo.background)
    expect(first_background.ancestor("label").find("input[type=radio]", visible: :all)).to be_checked
    expect(page).to have_no_css(%([data-color-screen]:not([hidden])))
    expect(page).to have_no_css(%(input[value="custom"]:checked), visible: :all)
    expect(page.evaluate_script(<<~JS)).to be(true)
      document.querySelector("[data-preview-role='book']").getBoundingClientRect().bottom <= window.innerHeight
    JS
    expect(page).to fit_the_phone_width

    chosen_background = Branding::Palette::BACKGROUNDS[1]
    within(%([data-color-tab="background_hex"])) { find(%([data-swatch="#{chosen_background}"]), visible: :all).ancestor("label").click }
    click_on "Destaque"

    expect(find(%([data-color-tab="accent_hex"]))).to be_visible
    expect(find(%([data-color-tab="background_hex"]), visible: :all)).to_not be_visible
    expect(page).to have_css(%([data-color-tab="accent_hex"] [data-swatch-row] [data-swatch]), visible: :all, minimum: 1)
    expect(find(%([data-color-swatch-target="preview"]), visible: :all)["data-preview-bg"]).to eq(chosen_background)

    within(%([data-color-tab="accent_hex"])) { click_on "Personalizar" }

    expect(page).to have_css(%([data-color-screen="accent_hex"]:not([hidden])))
    tone = find(%([data-color-screen="accent_hex"] [data-tone-group]:not([hidden]) input[data-tone]), match: :first, visible: :all)
    chosen_tone = tone.value
    tone.ancestor("label").click
    click_on "Usar esta cor"

    expect(page).to have_no_css(%([data-color-screen="accent_hex"]:not([hidden])))
    expect(find(%([data-color-tab="accent_hex"]), visible: :all)).to be_visible
    first_accent = find(%([data-color-tab="accent_hex"] [data-swatch-row] [data-swatch]), match: :first, visible: :all)
    expect(first_accent["data-swatch"]).to eq(chosen_tone)
    expect(first_accent.ancestor("label").find("input[type=radio]", visible: :all)).to be_checked
    expect(find(%([data-color-swatch-target="preview"]), visible: :all)["data-preview-accent"]).to eq(chosen_tone)

    previous_accent = chosen_tone
    within(%([data-color-tab="accent_hex"])) { click_on "Personalizar" }
    different_tone = all(%([data-color-screen="accent_hex"] [data-tone-group]:not([hidden]) input[data-tone]), visible: :all).find { |candidate| candidate.value != previous_accent }
    different_tone.ancestor("label").click
    find("[data-onboarding-target='back']").click

    restored_accent = find(%([data-color-tab="accent_hex"] [data-swatch-row] [data-swatch]), match: :first, visible: :all)
    expect(restored_accent["data-swatch"]).to eq(previous_accent)
    expect(restored_accent.ancestor("label").find("input[type=radio]", visible: :all)).to be_checked
    expect(find(%([data-color-swatch-target="preview"]), visible: :all)["data-preview-accent"]).to eq(previous_accent)
    expect(page).to have_no_css(%(input[value="custom"]:checked), visible: :all)
  end

  it "submits the color confirmed through Usar esta cor (AC3 submit)" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    click_on "Destaque"
    within(%([data-color-tab="accent_hex"])) { click_on "Personalizar" }
    tone = find(%([data-color-screen="accent_hex"] [data-tone-group]:not([hidden]) input[data-tone]), match: :first, visible: :all)
    chosen_tone = tone.value
    tone.ancestor("label").click
    click_on "Usar esta cor"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    fill_in "Preço", with: "90,00"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    find("label", text: "Ter", exact_text: true).click
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"
    click_on "Publicar minha página"

    expect(page).to have_current_path(%r{/final})
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.accent_hex).to eq(chosen_tone) }
  end
end
