require "rails_helper"

RSpec.describe "Owner brand colors tones selector", type: :system, js: true do
  it "offers the swatches, the plus and the customize card, colored tones and no native picker, fitting the phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    accent = find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"]))
    first_tone = accent.first("[data-tone]", visible: :all)["value"]
    expect(page).to have_css(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"] [data-swatch-row] [data-swatch]), count: Branding::Palette::BACKGROUNDS.size)
    expect(accent).to have_css("[data-swatch-row] [data-swatch]", count: Branding::Palette::ACCENTS.size)
    expect(accent).to have_text(Components::Form::ColorSwatches::CUSTOM_SUMMARY)
    expect(accent).to have_css("input[value='custom']", visible: :all)
    expect(page).to have_no_css("input[type=color]", visible: :all)
    expect(computed_hex(%(turbo-frame#tones-brand_600 [data-swatch="#{first_tone}"]), "backgroundColor")).to eq(first_tone)
    expect(page).to fit_the_phone_width
  end

  it "gives the hue bar and the neutral point a touch target of at least 44px" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    accent = %(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])
    expect(page.evaluate_script(%(document.querySelector('#{accent} input[data-hue]').getBoundingClientRect().height))).to be >= 44
    expect(page.evaluate_script(%(document.querySelector('#{accent} [data-neutral-point]').getBoundingClientRect().height))).to be >= 44
    expect(page.evaluate_script(%(document.querySelector('#{accent} [data-neutral-point]').getBoundingClientRect().width))).to be >= 44
  end

  it "saves the pink background with the blue accent in the tone the swatch shows for it" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    shown_blue = Branding::Tones.new(role: :brand_600, background: "#F6EEF2").nearest_valid("#5B9BFF")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#F6EEF2", allow_label_click: true) }
    find("turbo-frame#accent-swatches[complete]", visible: :all)
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) { choose(option: shown_blue, allow_label_click: true) }
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) do
      expect(tenant.reload.branding.brand_background).to eq("#F6EEF2")
      expect(tenant.branding.brand_600).to eq(shown_blue)
    end
  end

  it "turns a typed red over a blue background into the nearest valid tone, says so and paints it on the preview" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, brand_background: "#0000FF", brand_600: "#F2B33D")
    adjusted = Branding::Tones.new(role: :brand_600, background: "#0000FF").nearest_valid("#FF0000")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[brand_600_custom]", with: "#FF0000"
    end

    expect(adjusted).not_to eq("#FF0000")
    expect(page).to have_field("branding[brand_600_custom]", with: adjusted)
    expect(page).to have_css("[data-tone-advice]", text: "Ajustamos os tons para aparecerem bem neste fundo.")
    expect(page).to have_css(%([data-color-swatch-target="preview"][data-preview-accent="#{adjusted}"]))
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(adjusted)
  end

  it "adjusts a typed accent whose hue is fractional and saves it without a contrast error" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, brand_background: "#F6EEF2", brand_600: "#8E4B6B")
    adjusted = Branding::Tones.new(role: :brand_600, background: "#F6EEF2").nearest_valid("#F0617A")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[brand_600_custom]", with: "#F0617A"
    end
    find(%(turbo-frame#tones-brand_600 input[value="#{adjusted}"]:checked), visible: :all)

    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.brand_600).to eq(adjusted) }
  end

  it "moves the hue bar to the hue of the typed code" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, brand_background: "#F6EEF2", brand_600: "#8E4B6B")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    fill_in "branding[brand_600_custom]", with: "#F0617A"

    expect(page).to have_field("branding[brand_600_custom]", with: Branding::Tones.new(role: :brand_600, background: "#F6EEF2").nearest_valid("#F0617A"))
    expect(find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[data-hue])).value).to eq(Branding::Tones.hue_of("#F0617A").to_s)
  end

  it "reajusts the chosen accent when the background turns light, keeping the samples, and saves without error" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    reajusted = Branding::Palette.accent_suggestions(background: "#F4F6F8").first
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#F4F6F8", allow_label_click: true) }
    find(%(turbo-frame#accent-swatches input[value="#{reajusted}"]:checked), visible: :all)
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(reajusted).not_to eq("#F0617A")
    expect(page).to have_css("turbo-frame#accent-swatches [data-swatch]", count: Branding::Palette::ACCENTS.size)
    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.brand_600).to eq(reajusted) }
  end

  it "finds the chosen accent again after a second background change" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    reajusted = Branding::Palette.accent_suggestions(background: "#F4F6F8").first
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#F4F6F8", allow_label_click: true) }
    find(%(turbo-frame#accent-swatches input[value="#{reajusted}"]:checked), visible: :all)

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#16324A", allow_label_click: true) }

    expect(page).to have_css(%(turbo-frame#accent-swatches input[value="#F0617A"]:checked), visible: :all)
    expect(page).to have_css(%([data-color-swatch-target="preview"][data-preview-accent="#F0617A"]))
  end

  it "turns a typed white background into the nearest valid tone and says it adjusted" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    adjusted = Branding::Tones.new(role: :brand_background).nearest_valid("#FFFFFF")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[brand_background_custom]", with: "#FFFFFF"
    end

    expect(adjusted).not_to eq("#FFFFFF")
    expect(page).to have_field("branding[brand_background_custom]", with: adjusted)
    expect(page).to have_css("[data-tone-advice]")
  end

  it "lets the owner fix a stored white background by touching a tone, which changes the code and saves" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    branding = create(:branding, :with_background, tenant: tenant)
    ActsAsTenant.with_tenant(tenant) { branding.update_column(:brand_background, "#FFFFFF") }
    tones = Branding::Tones.new(role: :brand_background)
    valid_tone = tones.options(Branding::Tones::NEUTRAL).find { |hex| tones.valid?(hex) && !Branding::Palette::SUGGESTIONS.fetch(:brand_background).include?(hex) }
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) do
      expect(page).to have_no_css(%(turbo-frame#tones-brand_background input[type=radio]:checked), visible: :all)
      expect(page).to have_field("branding[brand_background_custom]", with: "#FFFFFF")
      choose(option: valid_tone, allow_label_click: true)
    end

    expect(page).to have_field("branding[brand_background_custom]", with: valid_tone)
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.brand_background).to eq(valid_tone) }
  end
end
