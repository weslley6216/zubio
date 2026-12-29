require "rails_helper"

RSpec.describe "Owner brand colors tones selector", type: :system, js: true do
  it "offers the swatches, the plus and the customize card, colored tones and no native picker, fitting the phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    accent = find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"]))
    expect(page).to have_css(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"] [data-swatch-row] [data-swatch]), count: Branding::Palette::BACKGROUNDS.size)
    expect(accent).to have_css("[data-swatch-row] [data-swatch]", count: Branding::Palette::ACCENTS.size)
    expect(accent).to have_text(Components::Form::ColorSwatches::CUSTOM_SUMMARY)
    expect(accent).to have_css("input[value='custom']", visible: :all)
    expect(page).to have_no_css("input[type=color]", visible: :all)
    expect(page).to fit_the_phone_width
  end

  it "shows Cor, Tom and the code field in the color in use when opening Personalizar, without touching the preview (AC1)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    preview_before = computed_hex("[data-preview-role='book']", "backgroundColor")

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      expect(page).to have_text(Components::Form::ColorSwatches::COR_LABEL)
      expect(page).to have_text(Components::Form::ColorSwatches::TOM_LABEL)
      expect(page).to have_field("branding[accent_hex_custom]", with: "#F0617A")
    end
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(preview_before)
  end

  it "reveals the green hue's tones and repaints the preview on one touch (AC2)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[value="145"]), visible: :all).ancestor("label").click

    checked = find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="145"] input[data-tone]:checked), visible: :all)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(checked.value.upcase)
  end

  it "touches Cor then Tom with no server round trip, repainting the preview all the same (AC3)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    preview_before = computed_hex("[data-preview-role='book']", "backgroundColor")
    page.driver.clear_network_traffic

    find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[value="145"]), visible: :all).ancestor("label").click
    group = %(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="145"])
    first_checked = find(%(#{group} input[data-tone]:checked), visible: :all).value
    other_tone = all(%(#{group} input[data-tone]), visible: :all).find { |tone| tone.value != first_checked }
    other_tone.ancestor("label").click

    network = page.driver.network_traffic
    expect(network.count { |exchange| %w[/owner/brand_color_tones /swatches.css /preview.css].any? { |path| exchange.url&.include?(path) } }).to eq(0)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).not_to eq(preview_before)
  end

  it "moves the code field and the preview to the touched Tom (AC4)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[value="145"]), visible: :all).ancestor("label").click
    group = %(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="145"])
    first_checked = find(%(#{group} input[data-tone]:checked), visible: :all).value
    other_tone = all(%(#{group} input[data-tone]), visible: :all).find { |tone| tone.value != first_checked }

    other_tone.ancestor("label").click

    expect(page).to have_field("branding[accent_hex_custom]", with: other_tone.value)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(other_tone.value.upcase)
  end

  it "offers only tones that read legibly on the background when touching the gray (AC5)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[value="neutral"]), visible: :all).ancestor("label").click

    tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")
    values = all(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="neutral"] input[data-tone]), visible: :all).map(&:value)
    expect(values).not_to be_empty
    expect(values).to all(satisfy { |hex| tones.valid?(hex) })
  end

  it "shows the dark background's own tones and a legible Agendar after switching from a light background (AC6, bug)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, background_hex: "#F6EEF2", accent_hex: Branding::Palette.accent_suggestions(background: "#F6EEF2").first)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#16324A", allow_label_click: true) }
    find("turbo-frame#accent-swatches[complete]", visible: :all)

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end

    tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")
    active_group = find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group]:not([hidden])), visible: :all)
    values = active_group.all("input[data-tone]", visible: :all).map(&:value)
    expect(values).not_to be_empty
    expect(values).to all(satisfy { |hex| tones.valid?(hex) })

    button = Branding::ColorScale.new(computed_hex("[data-preview-role='book']", "backgroundColor"))
    background = Branding::ColorScale.new(computed_hex("[data-preview-bg]", "backgroundColor"))
    expect(button.contrast_against(background)).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
  end

  it "migrates a custom accent that no longer stands out on the new background, with the advice, and saves cleanly (AC7)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F27D7D")
    migrated = Branding::Tones.new(role: :accent_hex, background: "#F6EEF2").nearest_valid("#F27D7D")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#F6EEF2", allow_label_click: true) }

    expect(migrated).not_to eq("#F27D7D")
    expect(page).to have_field("branding[accent_hex_custom]", with: migrated)
    expect(page).to have_css("[data-tone-advice]")

    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.accent_hex).to eq(migrated) }
  end

  it "marks the exact typed code as the first Tom of its hue (AC8)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[accent_hex_custom]", with: "#F0617A"
    end

    active_hue = Branding::Tones.hue_of("#F0617A")
    first_tone = find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="#{active_hue}"] input[data-tone]), visible: :all, match: :first)
    expect(first_tone.value).to eq("#F0617A")
    expect(first_tone.checked?).to be(true)
  end

  it "flags an incomplete typed code and keeps the previous preview, without a request (AC9)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    preview_before = computed_hex("[data-preview-role='book']", "backgroundColor")

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      page.driver.clear_network_traffic
      fill_in "branding[accent_hex_custom]", with: "#F06"
    end

    expect(page).to have_css("[data-color-error]", text: Components::Form::ColorSwatches::INVALID_HEX_MESSAGE, visible: :all)
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq(preview_before)
    network = page.driver.network_traffic
    expect(network.count { |exchange| %w[/owner/brand_color_tones /swatches.css /preview.css].any? { |path| exchange.url&.include?(path) } }).to eq(0)
  end

  it "has no hue range or neutral button; every Cor/Tom swatch is at least 44px; Cor wraps at six per row (AC10)" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
    end
    find(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[value="145"]), visible: :all).ancestor("label").click

    expect(page).to have_no_css("input[data-hue]", visible: :all)
    expect(page).to have_no_css("[data-neutral-point]", visible: :all)

    cor_swatches = page.evaluate_script(%(
      [...document.querySelectorAll('fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] input[name="hue-accent_hex"] + span[data-swatch]')].map((el) => el.getBoundingClientRect().toJSON())
    ))
    expect(cor_swatches.size).to eq(12)
    cor_swatches.each { |rectangle| expect(rectangle["width"]).to be >= 44; expect(rectangle["height"]).to be >= 44 }
    rows = cor_swatches.map { |rectangle| rectangle["top"] }.uniq
    expect(rows.size).to eq(2)
    expect(cor_swatches.count { |rectangle| rectangle["top"] == rows.min }).to eq(6)

    tone_swatches = page.evaluate_script(%(
      [...document.querySelectorAll('fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"] [data-tone-group="145"] input[data-tone] + span[data-swatch]')].map((el) => el.getBoundingClientRect().toJSON())
    ))
    expect(tone_swatches).not_to be_empty
    tone_swatches.each { |rectangle| expect(rectangle["width"]).to be >= 44; expect(rectangle["height"]).to be >= 44 }
    expect(page).to fit_the_phone_width
  end

  it "saves the pink background with the blue accent in the tone the swatch shows for it" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    shown_blue = Branding::Tones.new(role: :accent_hex, background: "#F6EEF2").nearest_valid("#5B9BFF")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) { choose(option: "#F6EEF2", allow_label_click: true) }
    find("turbo-frame#accent-swatches[complete]", visible: :all)
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) { choose(option: shown_blue, allow_label_click: true) }
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) do
      expect(tenant.reload.branding.background_hex).to eq("#F6EEF2")
      expect(tenant.branding.accent_hex).to eq(shown_blue)
    end
  end

  it "turns a typed white background into the nearest valid tone and says it adjusted" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    adjusted = Branding::Tones.new(role: :background_hex).nearest_valid("#FFFFFF")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[background_hex_custom]", with: "#FFFFFF"
    end

    expect(adjusted).not_to eq("#FFFFFF")
    expect(page).to have_field("branding[background_hex_custom]", with: adjusted)
    expect(page).to have_css("[data-tone-advice]")
  end

  it "lets the owner fix a stored white background by touching a tone, which changes the code and saves" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    branding = create(:branding, :with_background, tenant: tenant)
    ActsAsTenant.with_tenant(tenant) { branding.update_column(:background_hex, "#FFFFFF") }
    tones = Branding::Tones.new(role: :background_hex)
    valid_tone = tones.options(Branding::Tones::NEUTRAL).find { |hex| tones.valid?(hex) && !Branding::Palette::SUGGESTIONS.fetch(:background_hex).include?(hex) }
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::BACKGROUND_LABEL}"])) do
      expect(page).to have_no_css(%(turbo-frame#tones-background_hex input[type=radio]:checked), visible: :all)
      expect(page).to have_field("branding[background_hex_custom]", with: "#FFFFFF")
      find(%(input[value="neutral"]), visible: :all).ancestor("label").click
      find(%([data-tone-group="neutral"] input[value="#{valid_tone}"]), visible: :all).ancestor("label").click
    end

    expect(page).to have_field("branding[background_hex_custom]", with: valid_tone)
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.background_hex).to eq(valid_tone) }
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
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.accent_hex).to eq(reajusted) }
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

  it "adjusts a typed accent whose hue is fractional and saves it without a contrast error" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, background_hex: "#F6EEF2", accent_hex: "#8E4B6B")
    adjusted = Branding::Tones.new(role: :accent_hex, background: "#F6EEF2").nearest_valid("#F0617A")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"
    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[accent_hex_custom]", with: "#F0617A"
    end
    find(%(turbo-frame#tones-accent_hex input[value="#{adjusted}"]:checked), visible: :all)

    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text(Owner::BrandQuestionsController::NOTICE)
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.accent_hex).to eq(adjusted) }
  end
end
