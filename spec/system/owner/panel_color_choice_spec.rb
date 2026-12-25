require "rails_helper"

RSpec.describe "Owner panel color choice", type: :system, js: true do
  before { emulate_phone }

  it "previews and saves" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    choose(option: "#1D4ED8", allow_label_click: true)

    expect(computed_hex("[data-preview-role='panel-top']", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-preview-role='panel-top']", "borderBottomColor")).to eq("#E4EAEF")
    expect(computed("[data-preview-role='panel-top']", "borderBottomWidth")).to eq("1px")
    expect(computed_hex("[data-preview-role='panel-day']", "backgroundColor")).to eq("#1D4ED8")
    expect(page).to fit_the_phone_width

    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text("Painel atualizado.")
    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-preview-role='panel-day']", "backgroundColor")).to eq("#1D4ED8")
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#1D4ED8") }
  end

  it "goes back to following the brand" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#F0617A", background_hex: "#16324A")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    choose(option: "brand", allow_label_click: true)

    expect(computed_hex("[data-preview-role='panel-top']", "backgroundColor")).to eq("#FFFFFF")

    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    expect(page).to have_text("Painel atualizado.")
    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-preview-role='panel-day']", "backgroundColor")).to eq("#F0617A")
    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to be_nil }
  end

  it "moves an illegible code" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    adjusted = Branding::Tones.new(role: :panel).nearest_valid("#808080")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::PanelColor::GROUP_LABEL}"])) do
      find("[data-more-toggle]", visible: :all).ancestor("label").click
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[panel_color_custom]", with: "#808080"
    end

    expect(adjusted).not_to eq("#808080")
    expect(page).to have_field("branding[panel_color_custom]", with: adjusted)
    expect(page).to have_css("[data-tone-advice]", text: Components::Form::ColorTones::ADVICE_MESSAGE)
  end

  it "opens on a lowercase stored color" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5", panel_color: "#1d4ed8")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    expect(page).to have_css(%(input[name="branding[panel_color]"][value="#1D4ED8"]:checked), visible: :all)
    expect(computed_hex("[data-preview-role='panel-top']", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-preview-role='panel-day']", "backgroundColor")).to eq("#1D4ED8")
  end

  it "keeps the brand preview in the brand color" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant, panel_color: "#1D4ED8")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_colors_path}"

    expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq("#F0617A")
  end

  it "draws the swatch group label at the size the canvas asks for" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    expect(computed("legend span", "fontSize")).to eq("15px")
  end

  it "fits the panel color screen to the phone width in light and dark" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    expect(page).to fit_the_phone_width

    emulate_color_scheme("dark")
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    expect(page).to fit_the_phone_width
  end

  it "previews the panel color with the dark tones the panel wears in dark mode" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#F0617A", background_hex: "#16324A", panel_color: "#F9C5D9")
    emulate_color_scheme("dark")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_panel_colors_path}"

    scale = Branding::ColorScale.new("#F9C5D9")
    expect(computed_hex("[data-preview-role='panel-day']", "backgroundColor")).to eq("#F9C5D9")
    expect(computed_hex("[data-preview-role='panel-status']", "backgroundColor")).to eq(scale.tokens.fetch(900).upcase)
    expect(computed_hex("[data-preview-role='panel-emblem']", "backgroundColor")).to eq(computed_hex("[data-brand-initial]", "backgroundColor"))
  end

  it "shows the page accent in its own color even when the panel wears another one" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#F0617A", background_hex: "#16324A", panel_color: "#1D4ED8")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://barbearia-do-ze.zubio.com.br#{owner_settings_path}"

    expect(computed_hex("[data-setting='colors'] [data-chip='accent']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("[data-setting='panel'] [data-chip='panel']", "backgroundColor")).to eq("#1D4ED8")
    expect(page).to fit_the_phone_width
  end
end
