require "rails_helper"

RSpec.describe "Onboarding colors tones selector", type: :system, js: true do
  it "opens the same Cor/Tom selector; touching a Cor reveals its tones and repaints, with no new request (AC12)" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Escolher outras cores"
    click_on "Destaque"
    within(%([data-color-tab="accent_hex"])) { click_on "Personalizar" }
    find("turbo-frame#tones-accent_hex[complete]", visible: :all)
    preview_before = computed_hex("[data-preview-role='book']", "backgroundColor")
    page.driver.clear_network_traffic

    find(%([data-color-tab="accent_hex"] input[name='hue-accent_hex'][value='145']), visible: :all).ancestor("label").click

    checked = find(%([data-color-tab="accent_hex"] [data-tone-group="145"] input[data-tone]:checked), visible: :all)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(checked.value.upcase)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).not_to eq(preview_before)
    network = page.driver.network_traffic
    expect(network.count { |exchange| %w[/owner/brand_color_tones /swatches.css /preview.css].any? { |path| exchange.url&.include?(path) } }).to eq(0)
    tops = page.evaluate_script("[...document.querySelectorAll('input[name=\"hue-accent_hex\"] + span')].map((swatch) => swatch.getBoundingClientRect().top)")
    expect(tops.tally.values).to eq([ 6, 6 ])
    expect(page).to fit_the_phone_width
  end

  it "opens Cor and Tom in the chosen combination's own colors when starting from a logo suggestion (AC14)" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    click_on "Continuar"
    combo = Branding::Combos.new(brand: "#1E6FD0").to_a.first
    find(%(input[name='combo'][data-background='#{combo.background}']), visible: :all)

    click_on "Escolher outras cores"
    click_on "Destaque"
    within(%([data-color-tab="accent_hex"])) { click_on "Personalizar" }

    expect(page).to have_field("branding[accent_hex_custom]", with: combo.accent, visible: :all)
    expect(page).to have_css(%([data-color-tab="accent_hex"] [data-tone-group="#{Branding::Tones.nearest_hue(combo.accent)}"]:not([hidden]) input[value="#{combo.accent}"]:checked), visible: :all)
    expect(page).to have_css(%([data-color-tab="background_hex"] [data-tone-group="#{Branding::Tones.nearest_hue(combo.background)}"]:not([hidden]) input[value="#{combo.background}"]:checked), visible: :all)
    expect(find(%([data-color-swatch-target="preview"]), visible: :all)["data-preview-accent"]).to eq(combo.accent)
    expect(find(%([data-color-swatch-target="preview"]), visible: :all)["data-preview-bg"]).to eq(combo.background)
    expect(page).to fit_the_phone_width
  end
end
