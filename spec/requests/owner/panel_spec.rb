require "rails_helper"

RSpec.describe "Owner panel", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:owner) { create(:user, :with_professional, tenant: tenant, name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123") }

  describe "GET /owner/panel" do
    it "redirects to login when there is no active session" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_panel_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "greets the owner and shows the host's share link" do
      sign_in_owner(owner)

      get owner_panel_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Olá, #{owner.name}")
      expect(response.body).to include("Este é o painel de #{tenant.name}")
      expect(response.body).to include(tenant.canonical_host)
      expect(response.body).to include(Components::Owner::ShareLink::LABEL)
    end

    describe "tenant isolation" do
      it "names the host establishment and never another tenant's" do
        other = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
        sign_in_owner(owner)

        get owner_panel_path

        expect(response.body).to include(tenant.name)
        expect(response.body).not_to include(other.name)
      end
    end
  end
end
