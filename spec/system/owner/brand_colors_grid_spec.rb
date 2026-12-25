require "rails_helper"

RSpec.describe "Owner brand colors without JavaScript", type: :system do
  it "reaches the custom code field through the plus and saves a color off the suggestions" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{edit_owner_brand_colors_path}"

    within(%(fieldset[aria-label="#{Components::Owner::BrandQuestion::Colors::ACCENT_LABEL}"])) do
      choose(option: Branding::CUSTOM_COLOR_CHOICE, allow_label_click: true)
      fill_in "branding[accent_hex_custom]", with: "#7E22CE"
    end
    click_on Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL

    ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.accent_hex).to eq("#7E22CE") }
  end
end
