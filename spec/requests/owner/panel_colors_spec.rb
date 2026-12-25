require "rails_helper"

RSpec.describe "Owner panel colors", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/panel_colors/edit" do
    it "shows the title, the five panel suggestions, and marks following the brand when no color is stored" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      get edit_owner_panel_colors_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(Components::Owner::BrandQuestion::PanelColor::TITLE)
      Branding::Palette::PANEL.each { |hex| expect(response.body).to include(%(data-swatch="#{hex}")) }
      expect(response.body).to include(%(value="brand" checked))
    end

    it "marks the stored swatch, not the brand row, when a panel color is saved" do
      create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      get edit_owner_panel_colors_path

      expect(response.body).to include(%(value="#1D4ED8" checked))
      expect(response.body).not_to include(%(value="brand" checked))
    end

    it "sends an anonymous visitor to the login" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get edit_owner_panel_colors_path

      expect(response).to redirect_to(new_owner_session_path)
    end
  end

  describe "PATCH /owner/panel_colors" do
    it "stores a swatch chosen from the panel grid and redirects with its own notice" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { panel_color: "#1D4ED8" } }

      expect(response).to redirect_to(edit_owner_panel_colors_path)
      follow_redirect!
      expect(response.body).to include("Painel atualizado.")
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#1D4ED8") }
    end

    it "goes back to following the brand" do
      create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { panel_color: "brand" } }

      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to be_nil }
    end

    it "refuses an illegible custom code and keeps the stored color" do
      create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { panel_color: "custom", panel_color_custom: "#808080" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Branding::CONTRAST_MESSAGE)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#1D4ED8") }
    end

    it "refuses a blank custom code and keeps the stored color" do
      create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { panel_color: "custom", panel_color_custom: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#1D4ED8") }
    end

    it "leaves the stored panel color untouched when the field is absent from the request" do
      create(:branding, :with_panel_color, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { other: "x" } }

      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#1D4ED8") }
    end

    it "does not touch another establishment's panel color" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, :with_panel_color, tenant: other_tenant, accent_hex: "#4F46E5")
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      patch owner_panel_colors_path, params: { branding: { panel_color: "#6D28D9" } }

      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.panel_color).to eq("#6D28D9") }
      ActsAsTenant.with_tenant(other_tenant) { expect(other_tenant.branding.reload.panel_color).to eq("#1D4ED8") }
    end
  end
end
