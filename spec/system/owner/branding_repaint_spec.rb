require "rails_helper"

RSpec.describe "Owner branding repaint", type: :system, js: true do
  it "repaints the destination screen in the new color and confirms, with no manual reload" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_background, tenant: tenant)
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="Destaque"])) { find(%([data-row-option] [data-swatch="#F2B33D"])).click }
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_content(Owner::BrandQuestionsController::NOTICE)
    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-brand-initial]", "backgroundColor")).to eq("#99670A")
  end

  it "keeps the save button in the Zubio color while the owner picks a color" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_background, tenant: tenant)
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_colors_path}"
    submit_button = %(input[type="submit"][value="#{Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL}"])

    within(%(fieldset[aria-label="Destaque"])) { find(%([data-row-option] [data-swatch="#F2B33D"])).click }

    expect(page).to have_css(%([data-preview-accent="#F2B33D"] #{submit_button}))
    expect(computed_hex(submit_button, "backgroundColor")).to eq("#4F46E5")
  end

  it "keeps the save button of the other brand questions in the Zubio color" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant, accent_hex: "#0F766E")
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_name_path}"

    expect(computed_hex(%(input[type="submit"][value="#{Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL}"]), "backgroundColor")).to eq("#4F46E5")
  end

  it "paints the preview button, not the save button, in the accent being picked" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_background, tenant: tenant)
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="Destaque"])) { find(%([data-row-option] [data-swatch="#F2B33D"])).click }

    expect(page).to have_css(%([data-color-swatch-target="preview"][data-preview-accent="#F2B33D"]))
    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq("#F2B33D")
    expect(computed_hex(%(input[type="submit"][value="#{Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL}"]), "backgroundColor")).to eq("#4F46E5")
  end

  it "keeps the panel color save button in the Zubio color" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#F0617A", panel_color: "#1D4ED8")
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://estudio-aurora.zubio.com.br#{edit_owner_panel_colors_path}"

    expect(computed_hex(%(input[type="submit"][value="#{Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL}"]), "backgroundColor")).to eq("#4F46E5")
  end
end
